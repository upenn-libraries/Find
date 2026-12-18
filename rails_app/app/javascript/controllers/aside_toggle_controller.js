import { Controller } from "@hotwired/stimulus";

// Saves what is collapsed in the search aside, on its panel (shared/_search_aside). The panel toggles itself from
// its button, so this only keeps the cookie.
//
// The state is saved in a cookie shared by all library.upenn.edu sites, as JSON:
//   {"expanded":true,"details":{"articles-plus":false}}
// "expanded" is the aside itself; "details" is each section, by its data-search-aside-id. Anything missing is
// expanded. The server renders from the cookie (CatalogHelper).
//
//   <pennlibs-dialog data-controller="aside-toggle" data-action="pl:toggle->aside-toggle#toggled">
const COOKIE = "pennlibs-search-aside";
const COOKIE_DOMAIN = "library.upenn.edu";
const ONE_YEAR = 60 * 60 * 24 * 365;

export default class extends Controller {
  connect() {
    this.saveDetail = this.saveDetail.bind(this);
    // toggle does not bubble, so it is caught on the way down
    this.element.addEventListener("toggle", this.saveDetail, true);
  }

  disconnect() {
    this.element.removeEventListener("toggle", this.saveDetail, true);
  }

  // Only the column is saved: over the page, the panel always starts closed.
  toggled(event) {
    if (event.detail.wide) this.save(event.detail.open);
  }

  saveDetail(event) {
    if (event.target.dataset.searchAsideId) this.save(this.read().expanded !== false);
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
  // @param {boolean} expanded whether the aside is showing as a column
  save(expanded) {
    const sections = [...this.element.querySelectorAll("[data-search-aside-id]")];
    const state = {
      expanded,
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
