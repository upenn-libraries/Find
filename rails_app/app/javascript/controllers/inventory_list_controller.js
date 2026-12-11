import {Controller} from "@hotwired/stimulus";

// Keeps the ID of the open option in the URL and runs the expand/collapse all button
export default class extends Controller {
    static targets = [
        "option",
        "toggle",
    ];

    // Add holding ID to URL on page load (or controller connect)
    connect() {
        let openOption = this.optionTargets.find(option => option.open);
        if (openOption) this.addIDToURL(openOption.dataset.entryId);
        this.syncToggle();
    }

    // Add holding ID to URL when an option is opened
    optionToggled(event) {
        if (event.currentTarget.open) this.addIDToURL(event.currentTarget.dataset.entryId);
        this.syncToggle();
    }

    // Open every option, or close every option once they are all open
    toggleAll(event) {
        event.preventDefault();
        const open = !this.allOpen;
        this.optionTargets.forEach(option => option.open = open);
        this.syncToggle();
    }

    get allOpen() {
        return this.optionTargets.every(option => option.open);
    }

    // The button expands until every option is open, then collapses
    syncToggle() {
        if (!this.hasToggleTarget) return;
        const button = this.toggleTarget;
        button.textContent = this.allOpen ? button.dataset.collapseLabel : button.dataset.expandLabel;
        button.setAttribute('aria-expanded', String(this.allOpen));
    }

    // Set holding ID in URL and replace current history state
    addIDToURL(id) {
        let url = new URL(window.location.href);
        if(id && id.length > 0) {
            url.searchParams.set('hld_id', id);
        } else {
            url.searchParams.delete('hld_id');
        }
        history.replaceState(history.state, '', url);
    }
}
