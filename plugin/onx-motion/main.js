"use strict";

const { Plugin } = require("obsidian");

const FILE_PANE_SELECTOR =
  '.workspace-leaf-content[data-type="file-explorer"]';
const FILE_ITEM_SELECTOR = ".nav-file-title";
const ACTIVE_FILE_SELECTOR = ".nav-file-title.is-active";
const LEFT_TOGGLE_SELECTOR = ".sidebar-toggle-button.mod-left";
const TAB_SELECTOR = ".workspace-tab-header";
const TAB_CONTAINER_SELECTOR = ".workspace-tab-header-container";
const ACTIVE_TAB_SELECTOR = ".workspace-tab-header.is-active";
const TAB_INNER_SELECTOR = ".workspace-tab-header-inner";

module.exports = class OnxMotionPlugin extends Plugin {
  onload() {
    this.doc = this.app.workspace.containerEl.ownerDocument;
    this.win = this.doc.defaultView;
    this.pending = null;
    this.tabPending = null;
    this.overlay = null;
    this.origin = null;
    this.target = null;
    this.finishTimer = null;
    this.reducedMotion = this.win.matchMedia(
      "(prefers-reduced-motion: reduce)"
    );

    this.handlePointerDown = (event) => this.onPointerDown(event);
    this.handleClick = (event) => this.onClick(event);
    this.handleWindowResize = () => this.cleanup();

    this.doc.addEventListener("pointerdown", this.handlePointerDown, true);
    this.doc.addEventListener("click", this.handleClick, true);
    this.win.addEventListener("resize", this.handleWindowResize, {
      passive: true,
    });

    this.register(() => {
      this.doc.removeEventListener(
        "pointerdown",
        this.handlePointerDown,
        true
      );
      this.doc.removeEventListener("click", this.handleClick, true);
      this.win.removeEventListener("resize", this.handleWindowResize);
      this.cleanup();
    });
  }

  getEventElement(event) {
    if (event.target instanceof this.win.Element) {
      return event.target;
    }
    return event.target?.parentElement ?? null;
  }

  onPointerDown(event) {
    const target = this.getEventElement(event);
    if (event.button !== 0 || !target || this.reducedMotion.matches) {
      return;
    }

    if (target.closest(LEFT_TOGGLE_SELECTOR)) {
      return;
    }

    const tab = target.closest(TAB_SELECTOR);
    const tabContainer = tab?.closest(TAB_CONTAINER_SELECTOR);
    this.tabPending = null;
    if (tab && tabContainer) {
      const previousTab = tabContainer.querySelector(ACTIVE_TAB_SELECTOR);
      if (previousTab && previousTab !== tab) {
        this.tabPending = {
          container: tabContainer,
          previousTab,
          clickedTab: tab,
        };
      }
      return;
    }

    const item = target.closest(FILE_ITEM_SELECTOR);
    const pane = item?.closest(FILE_PANE_SELECTOR);
    this.pending = null;
    if (!item || !pane || item.classList.contains("is-active")) {
      return;
    }

    this.pending = {
      pane,
      previous: pane.querySelector(ACTIVE_FILE_SELECTOR),
      clicked: item,
    };
  }

  onClick(event) {
    const target = this.getEventElement(event);
    if (!target || target.closest(LEFT_TOGGLE_SELECTOR)) {
      return;
    }

    const tab = target.closest(TAB_SELECTOR);
    if (tab && this.tabPending && tab === this.tabPending.clickedTab) {
      const pending = this.tabPending;
      this.tabPending = null;
      this.animateTabSelection(
        pending.container,
        pending.previousTab,
        pending.clickedTab
      );
      return;
    }

    const item = target.closest(FILE_ITEM_SELECTOR);
    const pending = this.pending;
    this.pending = null;

    if (!item || !pending || item !== pending.clicked) {
      return;
    }

    if (
      pending.previous &&
      item !== pending.previous &&
      pending.previous.isConnected
    ) {
      this.animateFileSelection(pending.previous, item);
    }
  }

  animateFileSelection(previous, next) {
    const container = previous.closest(".nav-files-container");
    if (
      this.reducedMotion.matches ||
      !container ||
      previous.closest(FILE_PANE_SELECTOR) !== next.closest(FILE_PANE_SELECTOR)
    ) {
      return;
    }

    const geometry = this.getMotionGeometry(container, previous, next);
    if (
      !geometry ||
      geometry.to.top < 0 ||
      geometry.to.bottom > this.win.innerHeight
    ) {
      return;
    }

    const duration = Math.min(
      230,
      Math.max(180, 165 + Math.abs(geometry.to.top - geometry.from.top) * 0.18)
    );

    this.runMotion({
      container,
      previous,
      next,
      geometry,
      duration,
      overlayClass: "onx-sliding-selection",
      originClass: "onx-sliding-select-origin",
      targetClass: "onx-sliding-select-target",
      borderRadiusSource: next,
    });
  }

  animateTabSelection(container, previous, next) {
    if (this.reducedMotion.matches) {
      return;
    }

    const geometry = this.getMotionGeometry(container, previous, next);
    if (!geometry) {
      return;
    }

    const duration = Math.min(
      210,
      Math.max(160, 145 + Math.abs(geometry.to.left - geometry.from.left) * 0.55)
    );

    this.runMotion({
      container,
      previous,
      next,
      geometry,
      duration,
      overlayClass: "onx-sliding-tab-indicator",
      originClass: "onx-sliding-tab-origin",
      targetClass: "onx-sliding-tab-target",
      borderRadiusSource: next.querySelector(TAB_INNER_SELECTOR) ?? next,
    });
  }

  getMotionGeometry(container, previous, next) {
    const from = previous.getBoundingClientRect();
    const to = next.getBoundingClientRect();
    if (
      from.width <= 0 ||
      from.height <= 0 ||
      to.width <= 0 ||
      to.height <= 0
    ) {
      return null;
    }

    const containerRect = container.getBoundingClientRect();
    return {
      from: {
        left: from.left - containerRect.left + container.scrollLeft,
        top: from.top - containerRect.top + container.scrollTop,
      },
      to: {
        left: to.left - containerRect.left + container.scrollLeft,
        top: to.top - containerRect.top + container.scrollTop,
        bottom: to.bottom,
      },
      width: to.width,
      height: to.height,
    };
  }

  runMotion({
    container,
    previous,
    next,
    geometry,
    duration,
    overlayClass,
    originClass,
    targetClass,
    borderRadiusSource,
  }) {
    this.cleanup();

    const overlay = this.doc.createElement("div");
    overlay.className = overlayClass;
    overlay.style.width = `${geometry.width}px`;
    overlay.style.height = `${geometry.height}px`;
    overlay.style.transform = `translate3d(${geometry.from.left}px, ${geometry.from.top}px, 0)`;
    overlay.style.borderRadius =
      this.win.getComputedStyle(borderRadiusSource).borderRadius || "8px";

    container.appendChild(overlay);
    previous.classList.add(originClass);
    next.classList.add(targetClass);
    this.overlay = overlay;
    this.origin = previous;
    this.target = next;
    this.originClass = originClass;
    this.targetClass = targetClass;

    overlay.animate(
      [
        {
          transform: `translate3d(${geometry.from.left}px, ${geometry.from.top}px, 0)`,
        },
        {
          transform: `translate3d(${geometry.to.left}px, ${geometry.to.top}px, 0)`,
        },
      ],
      {
        duration,
        easing: "cubic-bezier(0.2, 0.78, 0.2, 1)",
        fill: "both",
      }
    );

    this.finishTimer = this.win.setTimeout(
      () => this.cleanup(),
      duration + 24
    );
  }

  cleanup() {
    if (this.finishTimer) {
      this.win.clearTimeout(this.finishTimer);
      this.finishTimer = null;
    }
    if (this.origin && this.originClass) {
      this.origin.classList.remove(this.originClass);
    }
    if (this.target && this.targetClass) {
      this.target.classList.remove(this.targetClass);
    }
    if (this.overlay) {
      this.overlay.remove();
    }

    this.overlay = null;
    this.origin = null;
    this.target = null;
    this.originClass = null;
    this.targetClass = null;
  }
};
