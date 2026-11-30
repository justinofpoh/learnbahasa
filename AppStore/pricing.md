# Bahasa Plus starting prices

Both subscription prices were saved and verified in App Store Connect on November 30, 2026. The US prices are about one-third of the previous amounts. Apple recalculated the storefront equivalents, and both plans became cheaper in all 175 storefronts.

| Product | Previous US price | Verified US price | Verified Indonesia price |
| --- | ---: | ---: | ---: |
| `com.justinpoh.bahasa.plus.annual` | $59.99 per year | $19.99 per year | Rp399.000 per year |
| `com.justinpoh.bahasa.plus.monthly` | $9.99 per month | $3.49 per month | Rp69.000 per month |

The paywall reads each storefront’s localized price from StoreKit through RevenueCat. The Xcode StoreKit configuration uses the US prices. Debug previews for IDR and EUR use the verified Indonesia and Germany prices.

Regular Debug builds use RevenueCat’s separate [Test Store offering](https://app.revenuecat.com/projects/19cf2030/product-catalog/offerings/ofrng90bb029ff2). The default offering assigns `yearly_1999` ($19.99, with a seven-day trial) and `monthly_349` ($3.49) to the Test Store. The App Store assignments use the product IDs in the table above.

For release QA, check both plans in TestFlight with a US sandbox account and a second storefront. Confirm the amount on the paywall and the Apple purchase sheet agree. Check the annual plan with a trial-eligible account and an account that already used its trial.

[Yearly subscription prices](https://appstoreconnect.apple.com/apps/6835048442/distribution/subscriptions/6836201804/pricing) · [Monthly subscription prices](https://appstoreconnect.apple.com/apps/6835048442/distribution/subscriptions/6836201067/pricing)
