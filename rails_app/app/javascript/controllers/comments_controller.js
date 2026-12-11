import { Controller } from "@hotwired/stimulus";

// The request form's comments, a details element: shown for the delivery choices that take comments and hidden for
// the rest (Fulfillment::DeliverableComponent, driven by request_options_controller through an outlet). Opening and
// closing is the details element's own.
export default class extends Controller {
  displayComments(value) {
    this.element.classList.toggle("d-none", !value);
    if (!value) this.element.open = false;
  }
}
