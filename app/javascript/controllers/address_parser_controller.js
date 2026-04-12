import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["query", "address", "city", "state", "country", "status"]

  parse(event) {
    event.preventDefault()
    const query = this.queryTarget.value.trim()
    if (!query) return

    this.statusTarget.textContent = "Looking up address..."
    this.statusTarget.classList.remove("hidden", "text-rose-dark")
    this.statusTarget.classList.add("text-brown-light")

    const url = `https://nominatim.openstreetmap.org/search?${new URLSearchParams({
      q: query,
      format: "json",
      addressdetails: "1",
      limit: "1"
    })}`

    fetch(url, {
      headers: { "User-Agent": "Tulip Travel App" }
    })
      .then(response => response.json())
      .then(data => {
        if (!data || data.length === 0) {
          this.statusTarget.textContent = "Couldn't find that address. Try being more specific, or fill in the fields below manually."
          this.statusTarget.classList.add("text-rose-dark")
          this.statusTarget.classList.remove("text-brown-light")
          return
        }

        const result = data[0]
        const addr = result.address || {}

        const street = [addr.house_number, addr.road].filter(Boolean).join(" ")
        const city = addr.city || addr.town || addr.village || addr.municipality || addr.hamlet || ""
        const state = addr.state || ""
        const country = addr.country || ""

        if (this.hasAddressTarget && street) {
          this.addressTarget.value = street
          this.highlight(this.addressTarget)
        }
        if (this.hasCityTarget && city) {
          this.cityTarget.value = city
          this.highlight(this.cityTarget)
        }
        if (this.hasStateTarget && state) {
          this.stateTarget.value = state
          this.highlight(this.stateTarget)
        }
        if (this.hasCountryTarget && country) {
          this.countryTarget.value = country
          this.highlight(this.countryTarget)
        }

        this.statusTarget.textContent = "Fields filled! Review and adjust if needed."
        this.statusTarget.classList.remove("text-rose-dark")
        this.statusTarget.classList.add("text-sage-dark")

        setTimeout(() => {
          this.statusTarget.classList.add("hidden")
        }, 3000)
      })
      .catch(() => {
        this.statusTarget.textContent = "Something went wrong. Please fill in the fields manually."
        this.statusTarget.classList.add("text-rose-dark")
        this.statusTarget.classList.remove("text-brown-light")
      })
  }

  handleKeydown(event) {
    if (event.key === "Enter") {
      this.parse(event)
    }
  }

  highlight(input) {
    input.classList.add("ring-2", "ring-sage")
    setTimeout(() => {
      input.classList.remove("ring-2", "ring-sage")
    }, 1500)
  }
}
