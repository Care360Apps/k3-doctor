# Workforce production notice host

The approved notice is `https://medic.care360hms.com/workforce-privacy.html`, version
`workforce-2026-11-21-v1`. The production Workforce status API and public
notice page advertise that pair.

The Python store-build validator and Dart runtime gate accept this exact HTTPS
URL, in addition to the existing Care360 Apps hostname policy. No other
care360hms.com host, path, query, fragment, credential, port or encoded
variant is newly trusted. Version validation, Workforce pilot flags, status
URL/version matching and explicit consent remain required.

The protected `play-internal-build` workflow environment must configure both
`K3_WORKFORCE_PRIVACY_NOTICE_URL` and
`K3_WORKFORCE_PRIVACY_NOTICE_VERSION` to those exact values. Verify live
backend status and page accessibility before building and again before
production release. This source change does not configure GitHub, deploy the
backend, sign a bundle, or establish full production acceptance.
