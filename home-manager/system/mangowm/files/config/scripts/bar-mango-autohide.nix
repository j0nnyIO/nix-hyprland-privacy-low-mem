{ pkgs }:
let
  src = pkgs.writeText "main.c" ''
    #define _POSIX_C_SOURCE 200809L
    #include <signal.h>
    #include <stdbool.h>
    #include <stdio.h>
    #include <stdlib.h>
    #include <string.h>
    #include <sys/wait.h>
    #include <time.h>
    #include <unistd.h>

    /* Screen & bar geometry (1920px screen, 1200px centered bar) */
    #define SCREEN_W 1920.0
    #define BAR_W 1200.0
    #define BAR_MIN_X ((SCREEN_W - BAR_W) / 2.0) /* 360.0 */
    #define BAR_MAX_X ((SCREEN_W + BAR_W) / 2.0) /* 1560.0 */

    #define SHOW_Y 4.0
    #define HIDE_Y 48.0
    #define POLL_NS 30000000L       /* 30ms polling */
    #define HIDE_DELAY_MS 350L      /* 350ms grace delay before hiding */

    static volatile sig_atomic_t running = 1;

    static void handle_sig(int sig) {
        (void)sig;
        running = 0;
    }

    static char *read_cmd(const char *cmd) {
        FILE *fp = popen(cmd, "r");
        if (!fp) return NULL;
        size_t cap = 4096, len = 0;
        char *buf = malloc(cap);
        if (!buf) { pclose(fp); return NULL; }
        size_t n;
        while ((n = fread(buf + len, 1, cap - len - 1, fp)) > 0) {
            len += n;
            if (len + 1 >= cap) {
                cap *= 2;
                char *nb = realloc(buf, cap);
                if (!nb) { free(buf); pclose(fp); return NULL; }
                buf = nb;
            }
        }
        buf[len] = '\0';
        pclose(fp);
        return buf;
    }

    static bool get_cursor_pos(double *out_x, double *out_y) {
        char *buf = read_cmd("mmsg get cursorpos 2>/dev/null");
        if (!buf) return false;

        const char *xp = strstr(buf, "\"x\":");
        const char *yp = strstr(buf, "\"y\":");
        if (!xp || !yp) { free(buf); return false; }

        char *endx = NULL, *endy = NULL;
        double x = strtod(xp + 4, &endx);
        double y = strtod(yp + 4, &endy);
        bool ok = (endx != xp + 4) && (endy != yp + 4);
        free(buf);

        if (ok) {
            *out_x = x;
            *out_y = y;
        }
        return ok;
    }

    static bool active_tag_has_windows(void) {
        bool active[16] = { false };
        char *tags_json = read_cmd("mmsg get all-tags 2>/dev/null");
        if (tags_json) {
            const char *p = tags_json;
            while ((p = strstr(p, "\"index\":")) != NULL) {
                int idx = atoi(p + 8);
                const char *act = strstr(p, "\"is_active\":");
                const char *next = strstr(p + 8, "\"index\":");
                if (act && (!next || act < next)) {
                    if (strncmp(act + 12, "true", 4) == 0 && idx >= 1 && idx < 16) {
                        active[idx] = true;
                    }
                }
                p += 8;
            }
            free(tags_json);
        }

        bool has_win = false;
        char *clients_json = read_cmd("mmsg get all-clients 2>/dev/null");
        if (clients_json) {
            const char *p = clients_json;
            while ((p = strstr(p, "\"tags\":[")) != NULL && !has_win) {
                const char *arr = p + 8;
                const char *endb = strchr(arr, ']');
                while (endb && arr < endb) {
                    int tid = (int)strtol(arr, (char **)&arr, 10);
                    if (tid >= 1 && tid < 16 && active[tid]) {
                        has_win = true;
                        break;
                    }
                    while (arr < endb && (*arr == ',' || *arr == ' ')) arr++;
                }
                p += 8;
            }
            free(clients_json);
        }
        return has_win;
    }

    static void eww_cmd(const char *subcmd) {
        pid_t pid = fork();
        if (pid == 0) {
            execl("${pkgs.eww}/bin/eww", "eww", subcmd, "bar", (char *)NULL);
            _exit(127);
        } else if (pid > 0) {
            waitpid(pid, NULL, 0);
        }
    }

    int main(void) {
        signal(SIGINT, handle_sig);
        signal(SIGTERM, handle_sig);
        signal(SIGHUP, SIG_IGN);

        bool hidden = true;
        long leave_elapsed_ms = 0;
        int win_check_ticks = 0;
        bool has_windows = true;
        struct timespec ts = { .tv_sec = 0, .tv_nsec = POLL_NS };

        while (running) {
            /* Check active-tag window occupancy every ~150ms (5 ticks) */
            if (win_check_ticks++ % 2 == 0) {
                has_windows = active_tag_has_windows();
            }

            if (!has_windows) {
                /* Empty workspace: keep bar permanently visible */
                leave_elapsed_ms = 0;
                if (hidden) {
                    eww_cmd("open");
                    hidden = false;
                }
            } else {
                /* Workspace has windows: auto-hide with horizontal bounds + hide delay */
                double x = 0.0, y = 0.0;
                if (get_cursor_pos(&x, &y)) {
                    bool in_x_zone = (x >= BAR_MIN_X && x <= BAR_MAX_X);

                    if (y <= SHOW_Y && in_x_zone) {
                        leave_elapsed_ms = 0;
                        if (hidden) {
                            eww_cmd("open");
                            hidden = false;
                        }
                    } else if (y > HIDE_Y && !hidden) {
                        leave_elapsed_ms += (POLL_NS / 1000000L);
                        if (leave_elapsed_ms >= HIDE_DELAY_MS) {
                            eww_cmd("close");
                            hidden = true;
                            leave_elapsed_ms = 0;
                        }
                    } else if (y <= HIDE_Y && !hidden) {
                        /* Reset timer if cursor moves back onto the open bar */
                        leave_elapsed_ms = 0;
                    }
                }
            }

            nanosleep(&ts, NULL);
        }

        return 0;
    }
  '';
in
pkgs.stdenv.mkDerivation {
  name = "bar-mango-autohide";
  dontUnpack = true;
  buildPhase = "$CC -O2 -Wall -Wextra ${src} -o bar-mango-autohide";
  installPhase = ''
    mkdir -p $out/bin
    cp bar-mango-autohide $out/bin/
  '';
}
