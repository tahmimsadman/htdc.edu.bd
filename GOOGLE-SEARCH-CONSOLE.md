# Google Search Console handoff

This project is hosted at:

`https://tahmimsadman.github.io/htdc.edu.bd/`

The homepage already contains the existing Google site-verification meta tag. Do not replace or remove it.

## 1. Inspect the live homepage

1. Open [Google Search Console](https://search.google.com/search-console).
2. Select the URL-prefix property `https://tahmimsadman.github.io/htdc.edu.bd/`.
3. Paste the full homepage URL into the top URL Inspection field:
   `https://tahmimsadman.github.io/htdc.edu.bd/`
4. Choose **Test Live URL**.
5. When the live test says the URL is available to Google, choose **Request Indexing**.

A request is not a guarantee of indexing or a ranking position. Google controls crawling and inclusion.

## 2. Submit the sitemap

1. Open **Sitemaps** in the same property.
2. Enter `sitemap.xml` in **Add a new sitemap**.
3. Submit it.
4. Recheck the status later. The sitemap contains one canonical page because this is a one-page website.

Sitemap URL:
`https://tahmimsadman.github.io/htdc.edu.bd/sitemap.xml`

## 3. Check indexing and search performance

- Use **Page indexing** to check whether the homepage is indexed and review any exclusion reason.
- Use **Performance → Search results** to track queries such as `Hazera Taju Degree College`, `হাজেরা তজু ডিগ্রী কলেজ`, and `HTDC Chattogram`.
- Compare clicks, impressions, click-through rate, and average position over a 28-day period.

## 4. Run a performance test

Use [PageSpeed Insights](https://pagespeed.web.dev/) with the project homepage URL. Test mobile and desktop separately. The repository also runs Lighthouse CI after pushes and on a weekly schedule; reports appear under the repository's **Actions** tab.

## Important

This is an independent educational and portfolio project, not the college's official website. Keep the distinction clear in search snippets and public descriptions. Verify current notices, admissions, schedules, and college contact information on the college's official website.
