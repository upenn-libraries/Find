import { Controller } from "@hotwired/stimulus";
import bootstrap from "bootstrap";

export default class extends Controller {
  static values = {
    contentSelector: String,
  };

  connect() {
    this.tooltip = new bootstrap.Tooltip(this.element, {
      container: "body",
      trigger: "hover focus",
      // Room for the arrow (bs-tooltip.css) and a small gap
      offset: [0, 10],
    });
  }

  disconnect() {
    this.tooltip?.dispose();
  }

  refresh(event) {
    if (event?.target && !event.target.contains(this.element)) return;

    const content = this.currentContent();
    if (!content) return;

    this.element.setAttribute("aria-label", content);
    this.element.setAttribute("data-bs-title", content);
    this.tooltip?.setContent({ ".tooltip-inner": content });
  }

  currentContent() {
    if (this.hasContentSelectorValue) {
      const source = this.element.querySelector(this.contentSelectorValue);
      if (source?.textContent) return source.textContent.trim();
    }

    return this.element.getAttribute("data-bs-title");
  }

  // Use as `data-action="click->tooltip#stop"` on a tooltip trigger that
  // lives inside another interactive element (e.g. a holding row anchor),
  // so clicking the trigger doesn't activate the wrapping element.
  stop(event) {
    event.preventDefault();
    event.stopPropagation();
  }
}
