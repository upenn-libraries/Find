import { Controller } from "@hotwired/stimulus";

// Submits the form as soon as a control in it changes, for a select that applies on its own, like the sort at the
// top of the sidebar (Catalog::SortComponent). Turbo turns the submission into a visit.
export default class extends Controller {
  submit() {
    this.element.requestSubmit();
  }
}
