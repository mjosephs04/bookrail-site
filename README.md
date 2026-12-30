# Bookrail legal site

A small static website for the Bookrail bookshelf and reading-tracker app: a landing page, a privacy policy, terms of use, and a support page. nginx serves it, and the container listens on the `PORT` environment variable so it can run on Google Cloud Run.

**This is a template, not legal advice, and it is not a certification that the app complies in every App Store storefront.** Have a lawyer review it before you rely on it. The iOS pages describe on-device storage, optional Scan with Gemini, Open Library, Apple search, and Apple billing. They do not describe an Android app.

## Review before you publish

Names and the effective date are set in [`site.config`](site.config). The narrative is in `public/privacy.html`, `public/terms.html`, and `public/support.html`.

| Setting | Value | What to confirm |
| --- | --- | --- |
| `legal_entity` | `BookRail LLC` | Operator of the iOS app and this website, and the privacy contact. |
| `app_store_seller` | `Forum 24 Platforms Corp.` | Seller shown on the App Store. Separate from the operator. |
| `copyright_holder` | `Mark Josephs` | Copyright owner. Separate from the operator and the seller. |
| `contact_email` | `bookfawnsupport@gmail.com` | Mailbox a person reads. |
| `postal_address` | `201 E 26th St STE 2A, New York, NY 10010` | Published controller address. |
| `phone` | `978 990-6970` | Published support number. |
| `effective_date` | `January 1, 2027` | Change it if this revision should take effect on a different day. |

Still confirm these facts, because the pages do not invent them:

- Gemini billing. The privacy policy does not say Google trains on photos, and it does not say Google is barred from doing so. After you confirm the project (the last documented one was `folio-gemini-9965441404`) and whether it is billed, replace the callout in `public/privacy.html` with one of the two paragraphs below and delete the other.
- Google's published 55-day abuse-monitoring description is quoted as Google's policy, not as Bookrail's deletion promise. Check that it applies to this project's image inputs.
- Cloud Run log retention is described as whatever this service's log sinks are set to. No 30-day, 90-day, or 24-month figure is stated.
- No EU or UK representative and no data protection officer are appointed.
- Scan with Gemini is off until the user turns it on, Spine Photo cropping stays on device, and there is no account, cloud library sync, product analytics, or crash SDK.
- Google's Gemini API terms restrict apps aimed at or likely to be accessed by under-18s. The site tells people under 18 not to enable the scan. It does not claim that a 13+ rating satisfies Google.
- The liability cap in `public/terms.html` remains the greater of fees paid in the prior 12 months or **US $50**.

**Unpaid Gemini, only if that is the verified project.** Google may use submitted images, prompts, and responses to improve its services, including machine learning models. Human reviewers may examine submissions. Do not send personal, confidential, or sensitive information. Google also keeps certain records for security, abuse monitoring, and legal obligations.

**Paid Gemini, only after the billed project is verified.** Under the paid Gemini API terms, Google does not use submitted images, prompts, or responses to improve its products. Google may retain and review information to detect misuse, protect the service, and comply with legal obligations. Do not claim that processing is retention-free.

The published service is `bookrail-site` in `us-central1`: <https://bookrail-site-9965441404.us-central1.run.app/privacy>. Redeploy that service so this URL does not change.

`site.config` values are nginx strings. Keep each value on one line inside double quotes.

## Pages

| URL | File |
| --- | --- |
| `/` | `public/index.html` |
| `/privacy` | `public/privacy.html` |
| `/terms` | `public/terms.html` |
| `/support` | `public/support.html` |

Clean URLs work without `.html`. A missing path returns the custom 404 page with status 404.

## Run locally

```bash
docker build -t bookrail-site .
docker run --rm -p 8080:8080 -e PORT=8080 bookrail-site
```

Open <http://localhost:8080/>, <http://localhost:8080/privacy>, <http://localhost:8080/terms>, and <http://localhost:8080/support>.

The image is `nginx:alpine`. HTML is cached for 5 minutes. CSS and SVG are cached for 1 day. After a text change, wait out the cache or hard-refresh.

## Deploy to Cloud Run

From this directory, with the [gcloud CLI](https://cloud.google.com/sdk/docs/install) logged in and a project selected.

### a. One command

```bash
gcloud run deploy bookrail-site --source . --region us-central1 --allow-unauthenticated
```

Use `us-central1` and the service name `bookrail-site`. That is the service already serving <https://bookrail-site-9965441404.us-central1.run.app>. A deploy to another region creates a different URL.

If gcloud asks to enable Cloud Run, Cloud Build, or Artifact Registry, accept. A `Dockerfile` is in this directory, so Cloud Build uses it instead of a generic buildpack. Cloud Run sets `PORT`. The container listens on that port. Source deploys store the image in an Artifact Registry repository named `cloud-run-source-deploy`, which gcloud creates the first time.

### b. Build and push the image yourself

Create the repository once:

```bash
gcloud services enable run.googleapis.com artifactregistry.googleapis.com
gcloud artifacts repositories create bookrail \
  --repository-format=docker \
  --location=us-central1 \
  --description="Bookrail site"
gcloud auth configure-docker us-central1-docker.pkg.dev
```

Then build, push, and deploy:

```bash
PROJECT_ID="$(gcloud config get-value project)"
IMAGE="us-central1-docker.pkg.dev/${PROJECT_ID}/bookrail/bookrail-site:latest"

docker build -t "$IMAGE" .
docker push "$IMAGE"

gcloud run deploy bookrail-site \
  --image "$IMAGE" \
  --region us-central1 \
  --allow-unauthenticated
```

Skip `repositories create` if the `bookrail` repository already exists.

### c. Map a custom domain later

`us-central1` is one of the regions where Cloud Run domain mappings are available. Google currently marks that feature as Preview and does not recommend it for production, because of latency. It is the direct mapping path. A global external Application Load Balancer in front of Cloud Run, or Firebase Hosting, is the production alternative if you need your own certificate or TLS 1.2 only.

1. Verify the base domain once per project, unless you bought the domain from Google:

   ```bash
   gcloud domains verify example.com
   ```

   Finish the Search Console step that command opens. For `www.example.com`, verify `example.com`.

2. Map the domain:

   ```bash
   gcloud beta run domain-mappings create \
     --service bookrail-site \
     --domain example.com \
     --region us-central1
   ```

3. Add the DNS records that command prints at your registrar. Cloud Run requests a managed certificate for you. Provisioning often takes about 15 minutes and can take up to 24 hours.

### d. URLs for the stores

The live host is `https://bookrail-site-9965441404.us-central1.run.app`.

**App Store Connect**

- Privacy Policy URL: `https://bookrail-site-9965441404.us-central1.run.app/privacy`
- Support URL: `https://bookrail-site-9965441404.us-central1.run.app/support`

This privacy policy describes the iPhone app. Do not paste it into Google Play as the policy for an Android build. The App Store privacy label is a separate form. The current label saying "Data Not Collected" needs its own review against photos sent to Gemini. That label is not updated by this website.

## Layout

```
site.config                  operator, seller, copyright, email, date
Dockerfile                   nginx:alpine, listens on PORT
nginx/default.conf.template  clean URLs, gzip, cache, 404
nginx/security-headers.conf  headers shared by every response
public/index.html            landing page
public/privacy.html          privacy policy
public/terms.html            terms of use
public/support.html          support and FAQ
public/404.html              not found
public/css/styles.css        the only stylesheet
public/favicon.svg
public/robots.txt
```

There is no JavaScript and no build step for the pages. nginx server-side includes print the values from `site.config` into the HTML when a page is requested.
