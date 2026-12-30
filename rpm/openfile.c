/* Asks the helper outside the sandbox (openurl.c) to open a downloaded file in the app for its type. */
#include <dbus/dbus.h>
#include <stdio.h>

#define NAME "io.github.dadosdude.FirefoxSfosGpu"

int main(int argc, char** argv) {
  if (argc != 2) return 2;
  DBusError err;
  dbus_error_init(&err);
  DBusConnection* c = dbus_bus_get_private(DBUS_BUS_SESSION, &err);
  if (!c) {
    fprintf(stderr, "open-file: %s\n", err.message);
    return 1;
  }
  dbus_connection_set_exit_on_disconnect(c, 0);
  DBusMessage* m = dbus_message_new_method_call(NAME, "/", NAME, "OpenFile");
  if (!m || !dbus_message_append_args(m, DBUS_TYPE_STRING, &argv[1], DBUS_TYPE_INVALID)) return 1;
  DBusMessage* r = dbus_connection_send_with_reply_and_block(c, m, 5000, &err);
  if (!r) fprintf(stderr, "open-file: %s\n", dbus_error_is_set(&err) ? err.message : "failed");
  int ok = r != NULL;
  if (r) dbus_message_unref(r);
  dbus_message_unref(m);
  dbus_connection_close(c);
  dbus_connection_unref(c);
  return !ok;
}
