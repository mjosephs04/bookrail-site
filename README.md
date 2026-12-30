# Bookrail legal site

A small static website for the Bookrail bookshelf and reading-tracker app: a landing page, a privacy policy, terms of use, and a support page. nginx serves it, and the container listens on the `PORT` environment variable so it can run on Google Cloud Run.

**This is a template, not legal advice.** Have a lawyer review it before you rely on it for the App Store or Google Play. Subscription terms, the liability cap, privacy disclosures, and governing law all need to match your company and the app you actually ship.

## Review before you publish

Every value below is set in one file: [`site.config`](site.config). Edit that file, then rebuild and redeploy. You do not need to repeat a name or email through the HTML.

| Setting | Default | What to do |
| --- | --- | --- |
| `legal_entity` | `[Your Company LLC]` | **Placeholder.** Replace with the legal name of the company that owns Bookrail. |
| `postal_address` | `[Street, city, state, postal code]` | **Placeholder.** Controllers are expected to publish an address. Apple also asks for one if these terms are your custom EULA. |
| `phone` | `[Phone number]` | **Placeholder.** Add a real support number, or remove the phone line from the contact blocks in `public/privacy.html`, `public/terms.html`, and `public/support.html`. |
| `contact_email` | `support@customsportssleeves.com` | Confirm this mailbox is monitored. It is the public support and privacy contact. |
| `effective_date` | `January 1, 2027` | Change this if you publish on a different day. |
| `app_name` | `Bookrail` | The name in the header and titles. |
| `tagline` | `your dream bookshelf, in your pocket` | The line on the landing page. |
| `governing_law` | `the State of New York, USA` | Confirm this is the law you want. |
| `courts` | `the state and federal courts located in the State of New York` | Confirm the forum. There is no arbitration clause and no class-action waiver. |
| `subscription_vendor` | `a subscription manager such as RevenueCat` | Name the vendor you actually use. |
| `analytics_vendor` | `an analytics provider` | Name the SDK (or say you do not use one, and delete that section). |
| `crash_vendor` | `a crash-reporting provider` | Name the SDK, or delete that section. |
| `metadata_vendor` | `book-metadata services` | Name the book API if you want to be specific. |
| `hosting_vendor` | `cloud hosting providers, including Google Cloud for this website (Cloud Run)` | Add the host of the app's account data if it is not Google Cloud. |
| `deletion_window` | `30 days` | **A promise.** Match it to the backend job that really deletes accounts. |
| `support_retention` | `24 months` | Match it to how long you keep email. |
| `diagnostics_retention` | `24 months` | Match it to the analytics and crash-tool settings. |
| `log_retention` | `90 days` | Match it to server-log retention. |
| `deletion_path` | `Settings, then Account, then Delete account` | Match the real in-app screen. |
| `restore_path` | `Settings, then Subscription, then Restore purchases` | Match the real in-app screen. |
| `import_path` | `Settings, then Import, then Goodreads` | Match the real in-app screen. |

Also confirm these statements in the HTML still describe the shipping app:

- An account stores shelves, progress, and notes on our servers. Sign-in with Apple or Google is described as optional ("if you sign in with Apple or Google").
- The camera is optional and is used only to identify a book from a spine or cover. The policy says the app does not read the photo library. The iOS camera purpose string and the Android permission text should say the same thing.
- The app does not collect precise GPS, contacts, or payment card numbers, and it does not show third-party ads.
- The liability cap in `public/terms.html` is the greater of fees paid in the prior 12 months or **US $50**. That number is written in the terms page, not in `site.config` (a `$` in `site.config` must be written as `$$`).
- Prices and billing periods are intentionally not invented here. They are whatever the App Store or Google Play sheet shows. Add specific prices if your lawyer wants them on the site.
- Account deletion does not cancel an Apple or Google subscription. The site says this on the privacy, terms, and support pages.
- Goodreads export steps follow Goodreads' current My Books → Import/export flow. Update `public/support.html` if Goodreads moves that button.
- If you offer the app to people in the EEA or the UK, you may need an Article 27 representative. The policy says one has not been appointed.
- If you submit this page as a custom EULA in App Store Connect, keep the Apple section. If you use Apple's standard EULA instead, say that in the terms so the two documents do not conflict.
- Colors live at the top of `public/css/styles.css`.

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
gcloud run deploy bookrail-site --source . --region us-east1 --allow-unauthenticated
```

If gcloud asks to enable Cloud Run, Cloud Build, or Artifact Registry, accept. A `Dockerfile` is in this directory, so Cloud Build uses it instead of a generic buildpack. Cloud Run sets `PORT`. The container listens on that port. Source deploys store the image in an Artifact Registry repository named `cloud-run-source-deploy`, which gcloud creates the first time.

### b. Build and push the image yourself

Create the repository once:

```bash
gcloud services enable run.googleapis.com artifactregistry.googleapis.com
gcloud artifacts repositories create bookrail \
  --repository-format=docker \
  --location=us-east1 \
  --description="Bookrail site"
gcloud auth configure-docker us-east1-docker.pkg.dev
```

Then build, push, and deploy:

```bash
PROJECT_ID="$(gcloud config get-value project)"
IMAGE="us-east1-docker.pkg.dev/${PROJECT_ID}/bookrail/bookrail-site:latest"

docker build -t "$IMAGE" .
docker push "$IMAGE"

gcloud run deploy bookrail-site \
  --image "$IMAGE" \
  --region us-east1 \
  --allow-unauthenticated
```

Skip `repositories create` if the `bookrail` repository already exists.

### c. Map a custom domain later

`us-east1` is one of the regions where Cloud Run domain mappings are available. Google currently marks that feature as Preview and does not recommend it for production, because of latency. It is the direct mapping path. A global external Application Load Balancer in front of Cloud Run, or Firebase Hosting, is the production alternative if you need your own certificate or TLS 1.2 only.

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
     --region us-east1
   ```

3. Add the DNS records that command prints at your registrar. Cloud Run requests a managed certificate for you. Provisioning often takes about 15 minutes and can take up to 24 hours.

### d. URLs for the stores

When the deploy finishes, Cloud Run prints a service URL like `https://bookrail-site-xxxxx-ue.a.run.app`. Use that host, or your custom domain, in the consoles.

**App Store Connect**

- Privacy Policy URL: `https://<your-domain>/privacy`
- Support URL: `https://<your-domain>/support`

**Google Play Console**

- Privacy policy URL (App content → Privacy policy): `https://<your-domain>/privacy`
- Use `https://<your-domain>/support` where Play asks for a website or support link.
- The contact email Play asks for should be the address in `site.config`.

## Layout

```
site.config                  legal entity, email, dates, vendors, in-app paths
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
