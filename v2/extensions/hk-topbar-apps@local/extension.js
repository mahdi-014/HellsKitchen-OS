// SPDX-License-Identifier: MIT
// HellsKitchen OS 2.0 — Native Lightweight Top Bar Pinned & Running Apps (GNOME Shell 50)
// Reads org.gnome.shell.favorite-apps directly (auto-syncs pin/unpin & native Super+1..9).
// Zero background daemons, zero polling, clean disable() teardown.

import Clutter from 'gi://Clutter';
import GLib from 'gi://GLib';
import Shell from 'gi://Shell';
import St from 'gi://St';

import {Extension} from 'resource:///org/gnome/shell/extensions/extension.js';
import * as AppFavorites from 'resource:///org/gnome/shell/ui/appFavorites.js';
import * as Main from 'resource:///org/gnome/shell/ui/main.js';
import * as PopupMenu from 'resource:///org/gnome/shell/ui/popupMenu.js';

const ICON_SIZE = 18;
const REBUILD_DEBOUNCE_MS = 45;
const TOOLTIP_DELAY_MS = 260;

export default class HKTopbarAppsExtension extends Extension {
    enable() {
        this._appSystem = Shell.AppSystem.get_default();
        this._tracker = Shell.WindowTracker.get_default();
        this._favorites = AppFavorites.getAppFavorites();

        this._rebuildId = 0;
        this._tooltipId = 0;
        this._activeMenu = null;
        this._menus = [];
        this._buttons = [];

        this._box = new St.BoxLayout({
            style_class: 'hk-topbar-apps',
            vertical: false,
            y_align: Clutter.ActorAlign.CENTER,
        });

        this._menuManager = new PopupMenu.PopupMenuManager(this._box);

        this._tooltip = new St.Label({
            style_class: 'hk-topbar-tooltip',
            visible: false,
        });
        Main.uiGroup.add_child(this._tooltip);

        // Insert right after Activities button in #panel's left box
        const leftBox = Main.panel._leftBox;
        const insertIdx = Math.min(1, leftBox.get_n_children());
        leftBox.insert_child_at_index(this._box, insertIdx);

        // Connect reactive signals (all torn down cleanly in disable())
        this._appSystem.connectObject(
            'app-state-changed', () => this._scheduleRebuild(),
            'installed-changed', () => this._scheduleRebuild(),
            this
        );
        this._favorites.connectObject(
            'changed', () => this._scheduleRebuild(),
            this
        );
        global.display.connectObject(
            'notify::focus-window', () => this._scheduleRebuild(),
            'window-created', () => this._scheduleRebuild(),
            this
        );
        Main.overview.connectObject(
            'showing', () => this._hideTooltip(),
            this
        );
        this._themeCtx = St.ThemeContext.get_for_stage(global.stage);
        this._themeCtx.connectObject(
            'changed', () => this._scheduleRebuild(),
            this
        );

        this._rebuild();
    }

    _scheduleRebuild() {
        if (this._rebuildId)
            GLib.source_remove(this._rebuildId);
        this._rebuildId = GLib.timeout_add(GLib.PRIORITY_DEFAULT, REBUILD_DEBOUNCE_MS, () => {
            this._rebuildId = 0;
            this._rebuild();
            return GLib.SOURCE_REMOVE;
        });
    }

    _getNormalWindows(app) {
        return app.get_windows().filter(w => !w.skip_taskbar && !w.get_transient_for());
    }

    _hideTooltip() {
        if (this._tooltipId) {
            GLib.source_remove(this._tooltipId);
            this._tooltipId = 0;
        }
        if (this._tooltip)
            this._tooltip.hide();
    }

    _showTooltipFor(actor, text) {
        this._hideTooltip();
        if (!text || !actor || !actor.get_stage())
            return;
        this._tooltipId = GLib.timeout_add(GLib.PRIORITY_DEFAULT, TOOLTIP_DELAY_MS, () => {
            this._tooltipId = 0;
            if (!actor.get_stage() || !actor.hover || this._activeMenu)
                return GLib.SOURCE_REMOVE;
            this._tooltip.text = text;
            this._tooltip.show();
            const [ax, ay] = actor.get_transformed_position();
            const [aw, ah] = actor.get_transformed_size();
            const tw = this._tooltip.get_width();
            const monitor = Main.layoutManager.primaryMonitor;
            let tx = Math.round(ax + (aw - tw) / 2);
            const ty = Math.round(ay + ah + 6);
            if (monitor) {
                tx = Math.max(monitor.x + 8, Math.min(monitor.x + monitor.width - tw - 8, tx));
            }
            this._tooltip.set_position(tx, ty);
            return GLib.SOURCE_REMOVE;
        });
    }

    _closeActiveMenu() {
        if (this._activeMenu) {
            this._activeMenu.close();
            this._activeMenu = null;
        }
    }

    _clearMenus() {
        this._closeActiveMenu();
        for (const menu of this._menus) {
            this._menuManager.removeMenu(menu);
            menu.destroy();
        }
        this._menus = [];
    }

    _onAppClicked(app, button) {
        this._hideTooltip();
        const eventBtn = button;

        if (eventBtn === Clutter.BUTTON_MIDDLE) {
            if (app.can_open_new_window())
                app.open_new_window(-1);
            else
                app.activate();
            return;
        }

        const wins = this._getNormalWindows(app);
        if (wins.length === 0) {
            app.activate();
            return;
        }

        const focusWin = global.display.focus_window;
        const focusIdx = focusWin ? wins.indexOf(focusWin) : -1;

        if (focusIdx >= 0) {
            if (wins.length === 1) {
                focusWin.minimize();
            } else {
                const next = wins[(focusIdx + 1) % wins.length];
                Main.activateWindow(next);
            }
        } else {
            Main.activateWindow(wins[0]);
        }
    }

    _openContextMenu(actor, app, isFav) {
        this._hideTooltip();
        this._closeActiveMenu();

        const menu = new PopupMenu.PopupMenu(actor, 0.5, St.Side.TOP);
        this._menuManager.addMenu(menu);
        Main.uiGroup.add_child(menu.actor);
        menu.actor.hide();
        this._menus.push(menu);

        const titleItem = new PopupMenu.PopupMenuItem(app.get_name(), {reactive: false});
        titleItem.label.style = 'font-weight: 600;';
        menu.addMenuItem(titleItem);
        menu.addMenuItem(new PopupMenu.PopupSeparatorMenuItem());

        if (app.can_open_new_window()) {
            menu.addAction('New Window', () => {
                app.open_new_window(-1);
            });
        }

        const appId = app.get_id();
        if (isFav) {
            menu.addAction('Unpin from Top Bar', () => {
                this._favorites.removeFavorite(appId);
            });
        } else {
            menu.addAction('Pin to Top Bar', () => {
                this._favorites.addFavorite(appId);
            });
        }

        if (this._getNormalWindows(app).length > 0) {
            menu.addMenuItem(new PopupMenu.PopupSeparatorMenuItem());
            menu.addAction('Quit', () => {
                app.request_quit();
            });
        }

        menu.connect('open-state-changed', (_m, open) => {
            if (!open) {
                if (this._activeMenu === menu)
                    this._activeMenu = null;
                GLib.idle_add(GLib.PRIORITY_DEFAULT_IDLE, () => {
                    const idx = this._menus.indexOf(menu);
                    if (idx >= 0) {
                        this._menus.splice(idx, 1);
                        this._menuManager.removeMenu(menu);
                        menu.destroy();
                    }
                    return GLib.SOURCE_REMOVE;
                });
            }
        });

        this._activeMenu = menu;
        menu.open(true);
    }

    _makeAppButton(app, isFav) {
        const wins = this._getNormalWindows(app);
        const running = wins.length > 0;
        const focusWin = global.display.focus_window;
        const focusApp = focusWin ? this._tracker.get_window_app(focusWin) : null;
        const focused = running && focusApp && focusApp.get_id() === app.get_id();

        const btnClasses = ['hk-topbar-app'];
        if (running) btnClasses.push('running');
        if (focused) btnClasses.push('focused');

        const dotClasses = ['hk-topbar-dot'];
        if (focused)
            dotClasses.push(wins.length > 1 ? 'multi' : 'focused');
        else if (running)
            dotClasses.push('running');

        const btn = new St.Button({
            style_class: btnClasses.join(' '),
            can_focus: true,
            reactive: true,
            track_hover: true,
            y_align: Clutter.ActorAlign.CENTER,
            accessible_name: app.get_name(),
        });

        const inner = new St.BoxLayout({
            style_class: 'hk-topbar-app-inner',
            vertical: true,
            x_align: Clutter.ActorAlign.CENTER,
            y_align: Clutter.ActorAlign.CENTER,
        });

        const icon = app.create_icon_texture(ICON_SIZE);
        icon.set_y_align(Clutter.ActorAlign.CENTER);
        const dot = new St.Widget({
            style_class: dotClasses.join(' '),
            x_align: Clutter.ActorAlign.CENTER,
        });

        inner.add_child(icon);
        inner.add_child(dot);
        btn.set_child(inner);

        btn.connect('button-release-event', (_a, event) => {
            const b = event.get_button();
            if (b === Clutter.BUTTON_SECONDARY) {
                this._openContextMenu(btn, app, isFav);
                return Clutter.EVENT_STOP;
            }
            if (b === Clutter.BUTTON_PRIMARY || b === Clutter.BUTTON_MIDDLE) {
                this._onAppClicked(app, b);
                return Clutter.EVENT_STOP;
            }
            return Clutter.EVENT_PROPAGATE;
        });

        btn.connect('notify::hover', () => {
            if (btn.hover)
                this._showTooltipFor(btn, app.get_name());
            else
                this._hideTooltip();
        });

        return btn;
    }

    _rebuild() {
        this._hideTooltip();
        this._clearMenus();
        this._box.destroy_all_children();
        this._buttons = [];

        const favApps = this._favorites.getFavorites();
        const favIds = new Set(favApps.map(a => a.get_id()));

        for (const app of favApps) {
            const btn = this._makeAppButton(app, true);
            this._box.add_child(btn);
            this._buttons.push(btn);
        }

        const extraRunning = this._appSystem.get_running().filter(app => {
            if (favIds.has(app.get_id()))
                return false;
            return this._getNormalWindows(app).length > 0;
        });

        if (extraRunning.length > 0) {
            this._box.add_child(new St.Widget({
                style_class: 'hk-topbar-sep',
                y_align: Clutter.ActorAlign.FILL,
            }));
            for (const app of extraRunning) {
                const btn = this._makeAppButton(app, false);
                this._box.add_child(btn);
                this._buttons.push(btn);
            }
        }

        // Compact App Grid button
        const gridBtn = new St.Button({
            style_class: 'hk-topbar-grid-btn',
            can_focus: true,
            reactive: true,
            track_hover: true,
            y_align: Clutter.ActorAlign.CENTER,
            accessible_name: 'Applications',
        });
        gridBtn.set_child(new St.Icon({
            icon_name: 'view-app-grid-symbolic',
            icon_size: 14,
        }));
        gridBtn.connect('clicked', () => {
            this._hideTooltip();
            if (Main.overview.visible) {
                Main.overview.hide();
            } else if (typeof Main.overview.showApps === 'function') {
                Main.overview.showApps();
            } else {
                Main.overview.show();
                Main.overview.dash.showAppsButton.checked = true;
            }
        });
        gridBtn.connect('notify::hover', () => {
            if (gridBtn.hover)
                this._showTooltipFor(gridBtn, 'Apps');
            else
                this._hideTooltip();
        });
        this._box.add_child(gridBtn);
    }

    disable() {
        if (this._rebuildId) {
            GLib.source_remove(this._rebuildId);
            this._rebuildId = 0;
        }
        this._hideTooltip();
        this._clearMenus();

        this._appSystem?.disconnectObject(this);
        this._favorites?.disconnectObject(this);
        global.display.disconnectObject(this);
        Main.overview.disconnectObject(this);
        this._themeCtx?.disconnectObject(this);

        if (this._tooltip) {
            Main.uiGroup.remove_child(this._tooltip);
            this._tooltip.destroy();
            this._tooltip = null;
        }
        if (this._box) {
            this._box.get_parent()?.remove_child(this._box);
            this._box.destroy();
            this._box = null;
        }
        this._menuManager = null;
        this._buttons = [];
    }
}
