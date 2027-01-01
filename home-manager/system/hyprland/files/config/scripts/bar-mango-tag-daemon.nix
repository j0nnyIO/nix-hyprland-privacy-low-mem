{ pkgs }:
let
  src = pkgs.writeText "main.c" ''
    #define _GNU_SOURCE
    #include <glob.h>
    #include <limits.h>
    #include <stdbool.h>
    #include <stdio.h>
    #include <stdlib.h>
    #include <string.h>
    #include <sys/stat.h>
    #include <unistd.h>

    #define MAX_TAGS 4
    #define MAX_SLOTS 4
    #define CACHE_SIZE 128

    typedef struct {
        char appid[128];
        char path[PATH_MAX];
    } IconCache;

    static IconCache cache[CACHE_SIZE];
    static int cache_count = 0;
    static char state_dir[PATH_MAX];

    static const char *TAGS[MAX_TAGS] = { "", "", "", "" };

    static const char *OVERRIDES[][2] = {
        { "helium", "helium-browser" },
        { "helium-browser", "helium-browser" },
        { "ytm-rs", "youtube-music" },
        { "vesktop", "discord" },
        { "foot", "utilities-terminal" },
        { "kitty", "kitty" },
        { NULL, NULL }
    };

    static bool file_exists(const char *p) {
        struct stat st;
        return p && p[0] && stat(p, &st) == 0 && S_ISREG(st.st_mode);
    }

    static bool try_icon_name(const char *name, char *out) {
        if (!name || !name[0]) return false;
        if (file_exists(name)) {
            snprintf(out, PATH_MAX, "%s", name);
            return true;
        }

        const char *home = getenv("HOME");
        const char *user = getenv("USER");
        char bases[4][PATH_MAX];
        int n_bases = 0;
        if (home) {
            snprintf(bases[n_bases++], PATH_MAX, "%s/.nix-profile/share", home);
            snprintf(bases[n_bases++], PATH_MAX, "%s/.local/share", home);
        }
        if (user) {
            snprintf(bases[n_bases++], PATH_MAX, "/etc/profiles/per-user/%s/share", user);
        }
        snprintf(bases[n_bases++], PATH_MAX, "/run/current-system/sw/share");

        const char *themes[] = { "hicolor", "Papirus", "Papirus-Dark", "Adwaita", "breeze" };
        const char *sizes[] = { "24x24", "32x32", "48x48", "scalable", "64x64", "16x16", "128x128" };
        const char *exts[] = { "png", "svg", "xpm" };

        char cand[PATH_MAX];
        for (int b = 0; b < n_bases; b++) {
            for (int e = 0; e < 3; e++) {
                snprintf(cand, sizeof(cand), "%s/pixmaps/%s.%s", bases[b], name, exts[e]);
                if (file_exists(cand)) { snprintf(out, PATH_MAX, "%s", cand); return true; }
            }
            for (int t = 0; t < 5; t++) {
                for (int s = 0; s < 7; s++) {
                    for (int e = 0; e < 3; e++) {
                        snprintf(cand, sizeof(cand), "%s/icons/%s/%s/apps/%s.%s",
                                 bases[b], themes[t], sizes[s], name, exts[e]);
                        if (file_exists(cand)) { snprintf(out, PATH_MAX, "%s", cand); return true; }
                    }
                }
            }
            for (int e = 0; e < 3; e++) {
                snprintf(cand, sizeof(cand), "%s/icons/*/*/apps/%s.%s", bases[b], name, exts[e]);
                glob_t g;
                if (glob(cand, GLOB_NOSORT, NULL, &g) == 0 && g.gl_pathc > 0) {
                    snprintf(out, PATH_MAX, "%s", g.gl_pathv[0]);
                    globfree(&g);
                    return true;
                }
                globfree(&g);
            }
        }
        return false;
    }

    static void find_desktop_icon(const char *appid, char *icon_out) {
        icon_out[0] = '\0';
        const char *home = getenv("HOME");
        const char *user = getenv("USER");
        char bases[4][PATH_MAX];
        int n_bases = 0;
        if (home) {
            snprintf(bases[n_bases++], PATH_MAX, "%s/.nix-profile/share", home);
            snprintf(bases[n_bases++], PATH_MAX, "%s/.local/share", home);
        }
        if (user) snprintf(bases[n_bases++], PATH_MAX, "/etc/profiles/per-user/%s/share", user);
        snprintf(bases[n_bases++], PATH_MAX, "/run/current-system/sw/share");

        char low[128];
        size_t i;
        for (i = 0; appid[i] && i < sizeof(low) - 1; i++) {
            low[i] = (appid[i] >= 'A' && appid[i] <= 'Z') ? (appid[i] + 32) : appid[i];
        }
        low[i] = '\0';

        const char *cands[2] = { appid, low };
        char path[PATH_MAX], line[512];
        for (int b = 0; b < n_bases; b++) {
            for (int c = 0; c < 2; c++) {
                snprintf(path, sizeof(path), "%s/applications/%s.desktop", bases[b], cands[c]);
                FILE *f = fopen(path, "r");
                if (!f) continue;
                while (fgets(line, sizeof(line), f)) {
                    if (strncmp(line, "Icon=", 5) == 0) {
                        char *val = line + 5;
                        val[strcspn(val, "\r\n")] = '\0';
                        snprintf(icon_out, 256, "%s", val);
                        fclose(f);
                        return;
                    }
                }
                fclose(f);
            }
        }
    }

    static const char *resolve_icon(const char *appid) {
        if (!appid || !appid[0]) return "/tmp/waybar-empty-icon";
        for (int i = 0; i < cache_count; i++) {
            if (strcmp(cache[i].appid, appid) == 0) return cache[i].path;
        }

        char resolved[PATH_MAX] = "/tmp/waybar-empty-icon";
        char low[128];
        size_t i;
        for (i = 0; appid[i] && i < sizeof(low) - 1; i++) {
            low[i] = (appid[i] >= 'A' && appid[i] <= 'Z') ? (appid[i] + 32) : appid[i];
        }
        low[i] = '\0';

        const char *ovr = NULL;
        for (int k = 0; OVERRIDES[k][0]; k++) {
            if (strcmp(OVERRIDES[k][0], low) == 0) { ovr = OVERRIDES[k][1]; break; }
        }

        char d_icon[256];
        find_desktop_icon(appid, d_icon);

        if ((ovr && try_icon_name(ovr, resolved)) ||
            (d_icon[0] && try_icon_name(d_icon, resolved)) ||
            try_icon_name(appid, resolved) ||
            try_icon_name(low, resolved) ||
            try_icon_name("application-x-executable", resolved)) {
        }

        if (cache_count < CACHE_SIZE) {
            snprintf(cache[cache_count].appid, sizeof(cache[cache_count].appid), "%s", appid);
            snprintf(cache[cache_count].path, sizeof(cache[cache_count].path), "%s", resolved);
            cache_count++;
        }
        return cache[cache_count - 1].path;
    }

    static char *read_cmd(const char *cmd) {
        FILE *fp = popen(cmd, "r");
        if (!fp) return NULL;
        size_t cap = 8192, len = 0;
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

    static void update_state(void) {
        bool active[MAX_TAGS] = { false };
        char slots[MAX_TAGS][MAX_SLOTS][128] = {{{0}}};
        int slot_cnt[MAX_TAGS] = { 0 };

        char *tags_json = read_cmd("mmsg get all-tags 2>/dev/null");
        if (tags_json) {
            const char *p = tags_json;
            while ((p = strstr(p, "\"index\":")) != NULL) {
                int idx = atoi(p + 8);
                const char *act = strstr(p, "\"is_active\":");
                const char *next = strstr(p + 8, "\"index\":");
                if (act && (!next || act < next)) {
                    if (strncmp(act + 12, "true", 4) == 0 && idx >= 1 && idx <= MAX_TAGS) {
                        active[idx - 1] = true;
                    }
                }
                p += 8;
            }
            free(tags_json);
        }

        char *clients_json = read_cmd("mmsg get all-clients 2>/dev/null");
        if (clients_json) {
            const char *p = clients_json;
            while ((p = strstr(p, "\"appid\":\"")) != NULL) {
                p += 9;
                const char *endq = strchr(p, '"');
                if (!endq) break;
                char appid[128] = {0};
                size_t alen = (size_t)(endq - p);
                if (alen >= sizeof(appid)) alen = sizeof(appid) - 1;
                memcpy(appid, p, alen);

                const char *next = strstr(endq, "\"appid\":\"");
                const char *tp = strstr(endq, "\"tags\":[");
                if (tp && (!next || tp < next)) {
                    const char *arr = tp + 8;
                    const char *endb = strchr(arr, ']');
                    while (endb && arr < endb) {
                        int tid = (int)strtol(arr, (char **)&arr, 10);
                        if (tid >= 1 && tid <= MAX_TAGS && slot_cnt[tid - 1] < MAX_SLOTS) {
                            snprintf(slots[tid - 1][slot_cnt[tid - 1]++], 128, "%s", appid);
                        }
                        while (arr < endb && (*arr == ',' || *arr == ' ')) arr++;
                    }
                }
                p = endq + 1;
            }
            free(clients_json);
        }

        char fpath[PATH_MAX];
        for (int t = 0; t < MAX_TAGS; t++) {
            const char *cls = active[t]
                ? (slot_cnt[t] > 0 ? "active-occupied" : "active")
                : (slot_cnt[t] > 0 ? "occupied" : "empty");

            snprintf(fpath, sizeof(fpath), "%s/tag-%d.json", state_dir, t + 1);
            FILE *f = fopen(fpath, "w");
            if (f) {
                fprintf(f, "{\"text\":\"%s\",\"class\":\"%s\"}\n", TAGS[t], cls);
                fclose(f);
            }

            for (int s = 0; s < MAX_SLOTS; s++) {
                snprintf(fpath, sizeof(fpath), "%s/tag-%d-app-%d", state_dir, t + 1, s);
                FILE *sf = fopen(fpath, "w");
                if (sf) {
                    const char *ipath = (s < slot_cnt[t]) ? resolve_icon(slots[t][s]) : "/tmp/waybar-empty-icon";
                    fprintf(sf, "%s\n", ipath);
                    fclose(sf);
                    }
                    }
                    }
                    (void)system("pkill -RTMIN+8 waybar 2>/dev/null");
                    }
                    int main(void) {
                        const char *rt = getenv("XDG_RUNTIME_DIR");
                        snprintf(state_dir, sizeof(state_dir), "%s/mango-bar", rt ? rt : "/tmp");
                        mkdir(state_dir, 0700);

                        update_state();

                        pid_t pid = fork();
                        if (pid == 0) {
                            FILE *w_tags = popen("mmsg watch all-tags 2>/dev/null", "r");
                            if (w_tags) {
                                char line[1024];
                                while (fgets(line, sizeof(line), w_tags)) {
                                    update_state();
                                }
                                pclose(w_tags);
                            }
                            _exit(0);
                        }

                        FILE *w_clients = popen("mmsg watch all-clients 2>/dev/null", "r");
                        if (w_clients) {
                            char line[1024];
                            while (fgets(line, sizeof(line), w_clients)) {
                                update_state();
                            }
                            pclose(w_clients);
                        }
                        return 0;
                    }
  '';
in
pkgs.stdenv.mkDerivation {
  name = "bar-mango-tag-daemon";
  dontUnpack = true;
  buildPhase = "$CC -O2 -Wall ${src} -o bar-mango-tag-daemon";
  installPhase = ''
    mkdir -p $out/bin
    cp bar-mango-tag-daemon $out/bin/
  '';
}
