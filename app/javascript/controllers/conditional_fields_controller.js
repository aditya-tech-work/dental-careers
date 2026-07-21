// app/javascript/controllers/conditional_fields_controller.js
import { Controller } from "@hotwired/stimulus";

const BIG_FUNCTIONS = ["general_dentist", "dental_hygienist", "specialist"];

export default class extends Controller {
  static targets = [
    "jobFunction",
    "bigSection",
    "revenueSection",
    "employmentType",
    "salaryField",
    "percentageField",
    "skill",
  ];

  connect() {
    this.toggleFunction();
    this.toggleEmployment();
  }

  toggleFunction() {
    const show = this.hasJobFunctionTarget && BIG_FUNCTIONS.includes(this.jobFunctionTarget.value);
    if (this.hasBigSectionTarget) this.bigSectionTarget.classList.toggle("hidden", !show);
    if (this.hasRevenueSectionTarget) this.revenueSectionTarget.classList.toggle("hidden", !show);
    if (this.hasJobFunctionTarget) {
      this.skillTargets.forEach((skill) => {
        skill.classList.toggle("hidden", skill.dataset.skillGroup !== this.jobFunctionTarget.value);
      });
    }
  }

  toggleEmployment() {
    const checked = [...this.employmentTypeTargets].filter((c) => c.checked).map((c) => c.value);
    if (this.hasSalaryFieldTarget)
      this.salaryFieldTarget.classList.toggle("hidden", !checked.includes("employed"));
    if (this.hasPercentageFieldTarget)
      this.percentageFieldTarget.classList.toggle(
        "hidden",
        !checked.some((v) => ["self_employed", "freelance", "percentage_based"].includes(v))
      );
  }
}
