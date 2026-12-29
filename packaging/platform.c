#include <fcntl.h>
#include <locale.h>
#include <sys/stat.h>

#ifdef _WIN32
#include <io.h>
#include <windows.h>
#else
#include <sys/file.h>
#include <unistd.h>
#endif

extern int g_open(const char *path, int flags, int mode);
#ifdef _WIN32
extern void g_subprocess_force_exit(void *child);
extern char *g_win32_get_package_installation_directory_of_module(void *module);
extern char *g_build_filename(const char *first, ...);
extern int g_file_test(const char *path, int test);
extern int g_setenv(const char *name, const char *value, int overwrite);
extern void g_free(void *ptr);
#else
extern void g_subprocess_send_signal(void *child, int signum);
#endif

void bf_private_files(void)
{
#ifndef _WIN32
    umask(0077);
#endif
}

void bf_configure_fonts(void)
{
#ifdef _WIN32
    char *prefix = g_win32_get_package_installation_directory_of_module(NULL);
    if (!prefix)
        return;

    char *config = g_build_filename(prefix, "etc", "fonts", "fonts.conf", NULL);
    if (g_file_test(config, 1)) {
        g_setenv("FONTCONFIG_FILE", config, 0);
        g_setenv("PANGOCAIRO_BACKEND", "fc", 0);
        g_setenv("GSK_RENDERER", "cairo", 0);
    }
    g_free(config);
    g_free(prefix);
#endif
}

void bf_numeric_locale(void)
{
    setlocale(LC_NUMERIC, "C");
}

void bf_stop_child(void *child)
{
#ifdef _WIN32
    g_subprocess_force_exit(child);
#else
    g_subprocess_send_signal(child, 15);
#endif
}

void bf_close_instance(int fd)
{
#ifdef _WIN32
    _close(fd);
#else
    close(fd);
#endif
}

int bf_lock_instance(const char *path)
{
#ifdef _WIN32
    int fd = g_open(path, _O_CREAT | _O_RDWR | _O_NOINHERIT, _S_IREAD | _S_IWRITE);
    if (fd < 0)
        return -1;
    OVERLAPPED offset = {0};
    if (LockFileEx((HANDLE)_get_osfhandle(fd), LOCKFILE_EXCLUSIVE_LOCK |
                   LOCKFILE_FAIL_IMMEDIATELY, 0, MAXDWORD, MAXDWORD, &offset))
        return fd;
#else
    int fd = g_open(path, O_CREAT | O_RDWR | O_CLOEXEC | O_NOFOLLOW, 0600);
    if (fd < 0)
        return -1;
    if (flock(fd, LOCK_EX | LOCK_NB) == 0)
        return fd;
#endif
    bf_close_instance(fd);
    return -1;
}
