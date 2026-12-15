#!/bin/bash
# Uploads the release build to the CDN. Runs in the release workflow's publish-s3 job, on the
# files the release build produced (build.release_files in .github/configuration.json), with
# VERSION set. Uploads only: it installs and builds nothing.
set -euo pipefail

: "${VERSION:?VERSION is not set}"

aws s3 cp example.html s3://branch-builds-usw2/example.html
aws s3 cp example.html s3://branch-cdn-usw2/example.html

aws s3 cp --content-type="text/javascript" dist/build.js s3://branch-cdn-usw2/branch-latest.js --cache-control "max-age=300"
aws s3 cp --content-type="text/javascript" --content-encoding="gzip" dist/build.min.js.gz "s3://branch-cdn-usw2/branch-v$VERSION.min.js" --cache-control "max-age=300"
aws s3 cp --content-type="text/javascript" --content-encoding="gzip" dist/build.min.js.gz s3://branch-cdn-usw2/branch-latest.min.js --cache-control "max-age=300"

aws cloudfront create-invalidation --distribution-id E10P37NG0GMER --paths /branch-latest.min.js /example.html
