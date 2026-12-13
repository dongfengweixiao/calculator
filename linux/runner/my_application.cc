#include "my_application.h"

#include <flutter_linux/flutter_linux.h>
#ifdef GDK_WINDOWING_X11
#include <gdk/gdkx.h>
#endif

#include "flutter/generated_plugin_registrant.h"

struct _MyApplication {
  GtkApplication parent_instance;
  char** dart_entrypoint_arguments;
};

G_DEFINE_TYPE(MyApplication, my_application, GTK_TYPE_APPLICATION)

// Called when first Flutter frame received.
static void first_frame_cb(MyApplication* self, FlView* view) {
  gtk_widget_show(gtk_widget_get_toplevel(GTK_WIDGET(view)));
}

// Implements GApplication::activate.
static void my_application_activate(GApplication* application) {
  MyApplication* self = MY_APPLICATION(application);
  GtkWindow* window =
      GTK_WINDOW(gtk_application_window_new(GTK_APPLICATION(application)));

  // Enable RGBA visual on X11 so GTK3 CSD shadow areas render transparently.
  GdkScreen* screen = gtk_widget_get_screen(GTK_WIDGET(window));
  GdkVisual* visual = gdk_screen_get_rgba_visual(screen);
  if (visual != nullptr && gdk_screen_is_composited(screen)) {
    gtk_widget_set_visual(GTK_WIDGET(window), visual);
  }

  // Round all 4 corners of the CSD window/decoration (matching Flutter's 12px
  // ClipRRect) and make the GTK window background transparent so square GTK
  // pixels do not bleed behind Flutter's rounded corners.
  g_autoptr(GtkCssProvider) css_provider = gtk_css_provider_new();
  gtk_css_provider_load_from_data(
      css_provider,
      "window.background.csd {\n"
      "  background-color: transparent;\n"
      "  background-image: none;\n"
      "  border-radius: 12px;\n"
      "}\n"
      "window.background.csd decoration,\n"
      "window.background.csd decoration-overlay {\n"
      "  border-radius: 12px;\n"
      "}\n"
      "window.background.csd.maximized,\n"
      "window.background.csd.maximized decoration,\n"
      "window.background.csd.maximized decoration-overlay,\n"
      "window.background.csd.fullscreen,\n"
      "window.background.csd.fullscreen decoration,\n"
      "window.background.csd.fullscreen decoration-overlay,\n"
      "window.background.csd.tiled,\n"
      "window.background.csd.tiled decoration,\n"
      "window.background.csd.tiled decoration-overlay,\n"
      "window.background.csd.tiled-top,\n"
      "window.background.csd.tiled-top decoration,\n"
      "window.background.csd.tiled-top decoration-overlay,\n"
      "window.background.csd.tiled-right,\n"
      "window.background.csd.tiled-right decoration,\n"
      "window.background.csd.tiled-right decoration-overlay,\n"
      "window.background.csd.tiled-bottom,\n"
      "window.background.csd.tiled-bottom decoration,\n"
      "window.background.csd.tiled-bottom decoration-overlay,\n"
      "window.background.csd.tiled-left,\n"
      "window.background.csd.tiled-left decoration,\n"
      "window.background.csd.tiled-left decoration-overlay {\n"
      "  border-radius: 0;\n"
      "}\n",
      -1, nullptr);
  gtk_style_context_add_provider_for_screen(
      screen, GTK_STYLE_PROVIDER(css_provider),
      GTK_STYLE_PROVIDER_PRIORITY_USER);

  // Attach an empty hidden widget as the CSD titlebar before realization so
  // GTK suppresses the system title bar while preserving CSD shadows/borders.
  GtkWidget* empty_titlebar = gtk_box_new(GTK_ORIENTATION_HORIZONTAL, 0);
  gtk_widget_set_no_show_all(empty_titlebar, TRUE);
  gtk_window_set_titlebar(window, empty_titlebar);

  gtk_window_set_title(window, "Calculator");
  gtk_window_set_default_size(window, 340, 540);

  g_autoptr(FlDartProject) project = fl_dart_project_new();
  fl_dart_project_set_dart_entrypoint_arguments(
      project, self->dart_entrypoint_arguments);

  FlView* view = fl_view_new(project);
  GdkRGBA background_color;
  gdk_rgba_parse(&background_color, "#00000000");
  fl_view_set_background_color(view, &background_color);
  gtk_container_add(GTK_CONTAINER(window), GTK_WIDGET(view));
  fl_register_plugins(FL_PLUGIN_REGISTRY(view));
  gtk_widget_show(GTK_WIDGET(view));
  // Show the window when Flutter renders.
  // Requires the view to be realized so we can start rendering.
  g_signal_connect_swapped(view, "first-frame", G_CALLBACK(first_frame_cb),
                           self);
  gtk_widget_realize(GTK_WIDGET(view));
  gtk_widget_grab_focus(GTK_WIDGET(view));
}

// Implements GApplication::local_command_line.
static gboolean my_application_local_command_line(GApplication* application,
                                                  gchar*** arguments,
                                                  int* exit_status) {
  MyApplication* self = MY_APPLICATION(application);
  // Strip out the first argument as it is the binary name.
  self->dart_entrypoint_arguments = g_strdupv(*arguments + 1);

  g_autoptr(GError) error = nullptr;
  if (!g_application_register(application, nullptr, &error)) {
    g_warning("Failed to register: %s", error->message);
    *exit_status = 1;
    return TRUE;
  }

  g_application_activate(application);
  *exit_status = 0;

  return TRUE;
}

// Implements GApplication::startup.
static void my_application_startup(GApplication* application) {
  // MyApplication* self = MY_APPLICATION(object);

  // Perform any actions required at application startup.

  G_APPLICATION_CLASS(my_application_parent_class)->startup(application);
}

// Implements GApplication::shutdown.
static void my_application_shutdown(GApplication* application) {
  // MyApplication* self = MY_APPLICATION(object);

  // Perform any actions required at application shutdown.

  G_APPLICATION_CLASS(my_application_parent_class)->shutdown(application);
}

// Implements GObject::dispose.
static void my_application_dispose(GObject* object) {
  MyApplication* self = MY_APPLICATION(object);
  g_clear_pointer(&self->dart_entrypoint_arguments, g_strfreev);
  G_OBJECT_CLASS(my_application_parent_class)->dispose(object);
}

static void my_application_class_init(MyApplicationClass* klass) {
  G_APPLICATION_CLASS(klass)->activate = my_application_activate;
  G_APPLICATION_CLASS(klass)->local_command_line =
      my_application_local_command_line;
  G_APPLICATION_CLASS(klass)->startup = my_application_startup;
  G_APPLICATION_CLASS(klass)->shutdown = my_application_shutdown;
  G_OBJECT_CLASS(klass)->dispose = my_application_dispose;
}

static void my_application_init(MyApplication* self) {}

MyApplication* my_application_new() {
  // Set the program name to the application ID, which helps various systems
  // like GTK and desktop environments map this running application to its
  // corresponding .desktop file. This ensures better integration by allowing
  // the application to be recognized beyond its binary name.
  g_set_prgname(APPLICATION_ID);

  return MY_APPLICATION(g_object_new(my_application_get_type(),
                                     "application-id", APPLICATION_ID, "flags",
                                     G_APPLICATION_NON_UNIQUE, nullptr));
}
