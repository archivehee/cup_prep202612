#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
REV=37ed2830b593f7d089846997cade8a792cfa7cf2
if [[ ! -d upstream/.git ]]; then
 git clone https://github.com/wsdm2027-cup/wsdm2027-cup.github.io.git upstream
fi
git -C upstream checkout --detach "$REV"
git -C upstream rev-parse HEAD
