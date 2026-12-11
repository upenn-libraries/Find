import { Controller } from "@hotwired/stimulus";
import bootstrap from "bootstrap";

// The button for the search aside, which it names with aria-controls.
//
// On wide screens the aside is a column and the button hides or shows it. The choice is saved in a cookie shared by
// all library.upenn.edu sites, and the server renders the aside hidden when it is set (CatalogHelper).
// On narrow screens the aside is a Bootstrap offcanvas and the button opens it.
//
//   <button aria-controls="search-aside" aria-expanded="true"
//           data-controller="aside-toggle" data-action="aside-toggle#toggle">
const COOKIE = "pennlibs_search_aside";
const COOKIE_DOMAIN = "library.upenn.edu";
const ONE_YEAR = 60 * 60 * 24 * 365;
const HIDDEN_CLASS = "fi-search-aside--hidden";
const WIDE = "(min-width: 1080px)"; // the breakpoint in fi-search-aside.css

export default class extends Controller {
  connect() {
    this.aside = document.getElementById(this.element.getAttribute("aria-controls"));
    this.wide = window.matchMedia(WIDE);
    this.sync = this.sync.bind(this);
    this.wide.addEventListener("change", this.sync);
    this.aside.addEventListener("shown.bs.offcanvas", this.sync);
    this.aside.addEventListener("hidden.bs.offcanvas", this.sync);
    this.sync();
  }

  disconnect() {
    this.wide.removeEventListener("change", this.sync);
    this.aside.removeEventListener("shown.bs.offcanvas", this.sync);
    this.aside.removeEventListener("hidden.bs.offcanvas", this.sync);
  }

  toggle() {
    if (this.wide.matches) {
      const hidden = this.aside.classList.toggle(HIDDEN_CLASS);
      this.save(hidden);
    } else {
      bootstrap.Offcanvas.getOrCreateInstance(this.aside).toggle();
    }
    this.sync();
  }

  // Keep aria-expanded in step with the aside: shown as a column, or open as an offcanvas.
  sync() {
    const expanded = this.wide.matches
      ? !this.aside.classList.contains(HIDDEN_CLASS)
      : this.aside.classList.contains("show");
    this.element.setAttribute("aria-expanded", String(expanded));
  }

  save(hidden) {
    const host = window.location.hostname;
    const shared = host === COOKIE_DOMAIN || host.endsWith(`.${COOKIE_DOMAIN}`);
    const parts = [`${COOKIE}=${hidden ? "hidden" : "shown"}`, "path=/", `max-age=${ONE_YEAR}`, "samesite=lax"];
    if (shared) parts.push(`domain=${COOKIE_DOMAIN}`);
    if (window.location.protocol === "https:") parts.push("secure");
    document.cookie = parts.join("; ");
  }
}
