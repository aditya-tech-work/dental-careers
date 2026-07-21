// app/javascript/controllers/cv_dropzone_controller.js
import { Controller } from "@hotwired/stimulus";

export default class extends Controller {
  static targets = ["dropzone", "input"];

  click() {
    this.inputTarget.click();
  }

  over(e) {
    e.preventDefault();
    this.dropzoneTarget.classList.add("border-blue-400");
  }
  leave() {
    this.dropzoneTarget.classList.remove("border-blue-400");
  }

  drop(e) {
    e.preventDefault();
    this.dropzoneTarget.classList.remove("border-blue-400");
    this.inputTarget.files = e.dataTransfer.files;
    this.submit();
  }

  submit() {
    if (this.inputTarget.files.length > 0) this.element.requestSubmit();
  }
}
