#!/bin/bash

SCRIPT_ROOT=$(realpath $(dirname $BASH_SOURCE))

. "${SCRIPT_ROOT}/build.common.sh" $@

echo "INFO: Building the core package feed."
bitbake packagefeed-ni-core
bitbake package-index

# ni-safemode-image wraps a safemode image built from this feed, so it can only
# be built once the feed is complete and indexed.
echo "INFO: Adding the safemode image package to the core package feed."
bitbake ni-safemode-image
bitbake package-index

# AB#2791248: Build the Linux Kernel to ensure CVEs are made available
bitbake linux-nilrt

# Run the SBOM-based CVE scan when requested (replaces the deprecated cve-check class)
if [ "${NILRT_SBOM_CVE_CHECK:-0}" = "1" ]; then
    bitbake --runall=sbom_cve_check_recipe packagefeed-ni-core linux-nilrt
fi