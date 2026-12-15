#!/bin/bash
# Uploads the staging build. Runs in the deploy-staging workflow's deploy job, from the directory
# holding the files the build job produced. Uploads only: it installs and builds nothing.
set -euo pipefail

aws s3 cp --content-type="text/javascript" --content-encoding="gzip" dist/build.min.js.gz s3://branch-builds-usw2/web-sdk/branch-latest.min.js
aws s3 cp --content-type="text/javascript" dist/build.js s3://branch-builds-usw2/web-sdk/branch.js

aws s3 cp example.html s3://branch-cdn-usw2/example-staging.html
aws s3 cp --content-type="text/javascript" --content-encoding="gzip" dist/build.min.js.gz s3://branch-cdn-usw2/branch-staging-latest.min.js --cache-control "max-age=300"

aws cloudfront create-invalidation --distribution-id E10P37NG0GMER --paths /branch-staging-latest.min.js /example-staging.html
