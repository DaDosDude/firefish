/*
 * D-Bus front for links that Sailfish apps send straight to the stock browser
 * (org.sailfishos.browser.ui /ui openUrl(as)). Activated by the service files
 * in rpm/dbus/, it takes the browser names, starts Firefox with the URLs and
 * exits after a few idle seconds. FFSFOS_OPENURL_NAMES (comma separated) and
 * FFSFOS_OPENURL_CMD override the names and the command, for testing.
 *
 * It also serves io.github.dadosdude.FirefoxSfosGpu.Raise (system D-Bus service file, `--raise` mode: owns only
 * that name), which the sandboxed Firefox launcher calls on every start: a second launch hands its URL
 * to the running Firefox and exits, so the existing window must be raised by the setgid
 * firefox-sfos-gpu-raise (FFSFOS_RAISE_CMD overrides it, for testing).
 *
 * OpenFile(s) on the same name opens a downloaded file in the app for its type (called by openfile.c).
 */
#include <dbus/dbus.h>
#include <signal.h>
#include <stdlib.h>
#include <string.h>
#include <limits.h>
#include <strings.h>
#include <sys/stat.h>
#include <sys/wait.h>
#include <time.h>
#include <unistd.h>

#define IFACE "org.sailfishos.browser.ui"
#define IDLE_S 5
#define RAISE_NAME "io.github.dadosdude.FirefoxSfosGpu"

static time_t last;

static void launch(char** urls, int n) {
  const char* cmd = getenv("FFSFOS_OPENURL_CMD");
  if (!cmd) cmd = "/usr/bin/invoker";
  char* args[n + 8];
  int i = 0;
  args[i++] = (char*)cmd;
  if (!getenv("FFSFOS_OPENURL_CMD")) {
    args[i++] = "--type=generic";
    args[i++] = "--id=firefox-sfos-gpu";
    args[i++] = "/usr/bin/firefox-sfos-gpu";
  }
  for (int k = 0; k < n; k++) args[i++] = urls[k];
  args[i] = NULL;
  if (fork() == 0) {
    setsid();
    execv(cmd, args);
    _exit(127);
  }
}

static void raise_window(void) {
  const char* cmd = getenv("FFSFOS_RAISE_CMD");
  if (!cmd) cmd = "/usr/libexec/firefox-sfos-gpu-raise";
  if (fork() == 0) {
    execl(cmd, cmd, (char*)NULL);
    _exit(127);
  }
}

/* The caller is sandboxed: only regular files in the home folder, and nothing that starts a program. */
static int open_file(const char* path) {
  const char* cmd = getenv("FFSFOS_OPENFILE_CMD");
  const char* home = getenv("HOME");
  char real[PATH_MAX];
  struct stat st;
  if (!cmd) cmd = "/usr/bin/xdg-open";
  if (!home || path[0] != '/' || !realpath(path, real)) return 0;
  size_t n = strlen(home);
  if (strncmp(real, home, n) || real[n] != '/' || strstr(real + n, "/.")) return 0;
  if (stat(real, &st) || !S_ISREG(st.st_mode) || (st.st_mode & 0111)) return 0;
  const char* dot = strrchr(real, '.');
  if (dot && (!strcasecmp(dot, ".desktop") || !strcasecmp(dot, ".service"))) return 0;
  pid_t pid = fork();
  if (pid == 0) {
    setsid();
    execl(cmd, cmd, real, (char*)NULL);
    _exit(127);
  }
  return pid > 0;
}

static DBusHandlerResult handle(DBusConnection* c, DBusMessage* m, void* d) {
  if (dbus_message_get_type(m) == DBUS_MESSAGE_TYPE_METHOD_CALL &&
      dbus_message_has_interface(m, RAISE_NAME) &&
      dbus_message_has_member(m, "Raise")) {
    last = time(NULL);
    raise_window();
    if (!dbus_message_get_no_reply(m)) {
      DBusMessage* r = dbus_message_new_method_return(m);
      dbus_connection_send(c, r, NULL);
      dbus_message_unref(r);
    }
    return DBUS_HANDLER_RESULT_HANDLED;
  }
  if (dbus_message_get_type(m) == DBUS_MESSAGE_TYPE_METHOD_CALL &&
      dbus_message_has_interface(m, RAISE_NAME) &&
      dbus_message_has_member(m, "OpenFile")) {
    const char* path = NULL;
    last = time(NULL);
    int ok = dbus_message_get_args(m, NULL, DBUS_TYPE_STRING, &path, DBUS_TYPE_INVALID) &&
             open_file(path);
    DBusMessage* r = ok ? dbus_message_new_method_return(m)
                        : dbus_message_new_error(m, RAISE_NAME ".Error.NotOpened",
                                                 "The file cannot be opened");
    dbus_connection_send(c, r, NULL);
    dbus_message_unref(r);
    return DBUS_HANDLER_RESULT_HANDLED;
  }
  if (dbus_message_get_type(m) != DBUS_MESSAGE_TYPE_METHOD_CALL ||
      !dbus_message_has_interface(m, IFACE))
    return DBUS_HANDLER_RESULT_NOT_YET_HANDLED;
  last = time(NULL);
  if (dbus_message_has_member(m, "openUrl")) {
    char** urls = NULL;
    int n = 0;
    if (dbus_message_get_args(m, NULL, DBUS_TYPE_ARRAY, DBUS_TYPE_STRING,
                              &urls, &n, DBUS_TYPE_INVALID)) {
      launch(urls, n);
      dbus_free_string_array(urls);
    }
  } else if (dbus_message_has_member(m, "activateNewTabView") ||
             dbus_message_has_member(m, "openSettings")) {
    launch(NULL, 0);
  } else {
    return DBUS_HANDLER_RESULT_NOT_YET_HANDLED;
  }
  if (!dbus_message_get_no_reply(m)) {
    DBusMessage* r = dbus_message_new_method_return(m);
    dbus_connection_send(c, r, NULL);
    dbus_message_unref(r);
  }
  return DBUS_HANDLER_RESULT_HANDLED;
}

int main(int argc, char** argv) {
  signal(SIGCHLD, SIG_IGN);
  DBusConnection* c = dbus_bus_get(DBUS_BUS_SESSION, NULL);
  if (!c) return 1;
  const char* names = getenv("FFSFOS_OPENURL_NAMES");
  if (!names) {
    names = argc > 1 && !strcmp(argv[1], "--raise")
                ? RAISE_NAME
                : RAISE_NAME ",org.sailfishos.browser,org.sailfishos.browser.ui";
  }
  char* list = strdup(names);
  int owned = 0;
  for (char* s = list, *t; (t = strtok_r(s, ",", &s));) {
    int r = dbus_bus_request_name(c, t, DBUS_NAME_FLAG_DO_NOT_QUEUE, NULL);
    owned |= r == DBUS_REQUEST_NAME_REPLY_PRIMARY_OWNER;
  }
  if (!owned) return 1;
  DBusObjectPathVTable vt = {.message_function = handle};
  dbus_connection_register_fallback(c, "/", &vt, NULL);
  last = time(NULL);
  while (dbus_connection_read_write_dispatch(c, 1000) &&
         time(NULL) - last < IDLE_S)
    ;
  return 0;
}
