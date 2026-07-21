// app/javascript/controllers/conditional_fields_controller.js
import { Controller } from "@hotwired/stimulus"

const BIG_FUNCTIONS = ["general_dentist", "dental_hygienist", "specialist"]

export default class extends Controller {
  static targets = ["jobFunction", "bigSection", "revenueSection", "employmentType", "salaryField", "percentageField"]

  connect() { this.toggleFunction(); this.toggleEmployment() }

  toggleFunction() {
    const show = BIG_FUNCTIONS.includes(this.jobFunctionTarget.value)
    this.bigSectionTarget.classList.toggle("hidden", !show)
    this.revenueSectionTarget.classList.toggle("hidden", !show)
  }

  toggleEmployment() {
    const checked = [...this.employmentTypeTargets].filter(c => c.checked).map(c => c.value)
    this.salaryFieldTarget.classList.toggle("hidden", !checked.includes("employed"))
    this.percentageFieldTarget.classList.toggle("hidden",
      !checked.some(v => ["self_employed", "freelance", "percentage_based"].includes(v)))
  }
}