import { Controller } from "@hotwired/stimulus";

// Remembers whether a details element was left open or closed, for the rest of the browser session.
//
//   <details data-controller="details-memory" data-details-memory-key-value="articles-plus"
//            data-details-memory-default-open-value="true" data-action="toggle->details-memory#save">
//
// Render the element closed; this opens it on connect. sessionStorage can be unavailable (private windows), in
// which case the element uses its default.
export default class extends Controller {
  static values = { key: String, defaultOpen: { type: Boolean, default: true } };

  connect() {
    const remembered = this.read();
    this.element.open = remembered === null ? this.defaultOpenValue : remembered === "open";
  }

  save() {
    try {
      sessionStorage.setItem(this.storageKey, this.element.open ? "open" : "closed");
    } catch {
      // nothing to do: the element still works, it just won't be remembered
    }
  }

  read() {
    try {
      return sessionStorage.getItem(this.storageKey);
    } catch {
      return null;
    }
  }

  get storageKey() {
    return `details-memory:${this.keyValue}`;
  }
}
