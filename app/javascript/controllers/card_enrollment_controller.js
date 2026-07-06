// app/javascript/controllers/card_enrollment_controller.js
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static values = { publishableKey: String }

  connect() {
    const numberEl = this.element.querySelector("#card-number-element")
    if (numberEl.dataset.mounted === "true") return

    this.stripe = Stripe(this.publishableKeyValue)
    const elements = this.stripe.elements()

    const style = {
      base: { fontSize: "16px", color: "#1a1a1a", "::placeholder": { color: "#9ca3af" } }
    }

    this.cardNumber = elements.create("cardNumber", { style })
    this.cardExpiry = elements.create("cardExpiry", { style })
    this.cardCvc = elements.create("cardCvc", { style })

    this.cardNumber.mount(numberEl)
    this.cardExpiry.mount(this.element.querySelector("#card-expiry-element"))
    this.cardCvc.mount(this.element.querySelector("#card-cvc-element"))
    numberEl.dataset.mounted = "true"

    this.cardNumber.on("change", (event) => {
      this.element.querySelector("#card-errors").textContent = event.error ? event.error.message : ""
    })
  }

  async submit(event) {
    event.preventDefault()
    const { paymentMethod, error } = await this.stripe.createPaymentMethod({
      type: "card",
      card: this.cardNumber,
    })
    if (error) {
      this.element.querySelector("#card-errors").textContent = error.message
      return
    }

    const input = document.createElement("input")
    input.type = "hidden"
    input.name = "stripe_payment_method_id"
    input.value = paymentMethod.id
    this.element.querySelector("form").appendChild(input)
    this.element.querySelector("form").requestSubmit()
  }
}
