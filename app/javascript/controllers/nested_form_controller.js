import { Controller } from "@hotwired/stimulus";

export default class extends Controller {
  static targets = ["container", "template"];

  add(event) {
    event.preventDefault();
    const key = `${Date.now()}_${Math.floor(Math.random() * 1000)}`;
    this.containerTarget.insertAdjacentHTML(
      "beforeend",
      this.templateTarget.innerHTML.replaceAll("NEW_RECORD", key)
    );
  }

  remove(event) {
    event.preventDefault();
    const record = event.target.closest("[data-nested-form-target='record']");
    const destroyField = record.querySelector("input[name$='[_destroy]']");
    if (destroyField && destroyField.name.match(/\[\d+\]/)) {
      destroyField.value = "1";
      record.hidden = true;
    } else {
      record.remove();
    }
  }
}
