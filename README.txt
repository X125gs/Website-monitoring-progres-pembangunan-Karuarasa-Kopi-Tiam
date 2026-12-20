KARUARASA KOPI TIAM — NETLIFY BLOBS V37

DEPLOYMENT
1. Extract this ZIP.
2. Upload the CONTENTS of the site folder to the ROOT of a GitHub repository.
   The root must contain index.html, netlify.toml, package.json, README.txt, and the netlify folder.
3. Connect that GitHub repository to Netlify.
4. Netlify reads netlify.toml automatically. Expected settings:
   - Build command: empty
   - Publish directory: .
   - Functions directory: netlify/functions
5. Deploy and verify that project-data and project-photos appear under Netlify Functions.

IMPORTANT
- netlify.toml uses actual line breaks; do not replace them with literal \n characters.
- Cloud progress and photo data start empty. Existing local V35 browser data is not migrated.
- The 37 RAB items and schedule remain embedded in the site.
- Photo uploads should be modest in size; large photos/batches may exceed serverless request limits.
- The inherited Admin password check is still client-side only. The API write endpoints are not protected by server-side authentication. Do not use for sensitive or production-critical data until server-side Admin authentication is implemented.
- This project has not been deployed or tested against the user's Netlify account.
