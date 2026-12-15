import { Controller } from "@hotwired/stimulus";
import bootstrap from "bootstrap";

// The button for the search aside, which it names with aria-controls.
//
// On wide screens the aside is a column and the button hides or shows it. On narrow screens the aside is a Bootstrap
// offcanvas and the button opens it.
//
// The state is saved in a cookie shared by all library.upenn.edu sites, as JSON:
//   {"expanded":true,"details":{"articles-plus":false}}
// "expanded" is the aside itself; "details" is each section, by its data-search-aside-id. Anything missing is
// expanded. The server renders from the cookie (CatalogHelper).
//
//   <button aria-controls="search-aside" aria-expanded="true"
//           data-controller="aside-toggle" data-action="aside-toggle#toggle">
const COOKIE = "pennlibs-search-aside";
const COOKIE_DOMAIN = "library.upenn.edu";
const ONE_YEAR = 60 * 60 * 24 * 365;
const HIDDEN_CLASS = "fi-search-aside--hidden";
const WIDE = "(min-width: 1080px)"; // the breakpoint in fi-search-aside.css

export default class extends Controller {
  connect() {
    this.aside = document.getElementById(this.element.getAttribute("aria-controls"));
    this.wide = window.matchMedia(WIDE);
    this.sync = this.sync.bind(this);
    this.saveDetail = this.saveDetail.bind(this);
    // toggle does not bubble, so it is caught on the way down
    this.aside.addEventListener("toggle", this.saveDetail, true);
    this.wide.addEventListener("change", this.sync);
    this.aside.addEventListener("shown.bs.offcanvas", this.sync);
    this.aside.addEventListener("hidden.bs.offcanvas", this.sync);
    this.sync();
  }

  disconnect() {
    this.aside.removeEventListener("toggle", this.saveDetail, true);
    this.wide.removeEventListener("change", this.sync);
    this.aside.removeEventListener("shown.bs.offcanvas", this.sync);
    this.aside.removeEventListener("hidden.bs.offcanvas", this.sync);
  }

  toggle() {
    if (this.wide.matches) {
      this.aside.classList.toggle(HIDDEN_CLASS);
      this.save();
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

  saveDetail(event) {
    if (event.target.dataset.searchAsideId) this.save();
  }

  // @returns {Object} the saved state, or an empty one when there is no cookie or it cannot be read
  read() {
    const value = document.cookie.split("; ").find((pair) => pair.startsWith(`${COOKIE}=`))?.slice(COOKIE.length + 1);
    try {
      const state = JSON.parse(decodeURIComponent(value));
      return state && typeof state === "object" ? state : {};
    } catch {
      return {};
    }
  }

  // Sections saved by other sites are kept, since this page may not have them.
  save() {
    const sections = [...this.aside.querySelectorAll("[data-search-aside-id]")];
    const state = {
      expanded: !this.aside.classList.contains(HIDDEN_CLASS),
      details: {
        ...this.read().details,
        ...Object.fromEntries(sections.map((section) => [section.dataset.searchAsideId, section.open])),
      },
    };
    const host = window.location.hostname;
    const shared = host === COOKIE_DOMAIN || host.endsWith(`.${COOKIE_DOMAIN}`);
    const parts = [
      `${COOKIE}=${encodeURIComponent(JSON.stringify(state))}`,
      "path=/",
      `max-age=${ONE_YEAR}`,
      "samesite=lax",
    ];
    if (shared) parts.push(`domain=${COOKIE_DOMAIN}`);
    if (window.location.protocol === "https:") parts.push("secure");
    document.cookie = parts.join("; ");
  }
}
