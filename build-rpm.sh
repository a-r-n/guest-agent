#!/bin/env bash
#
# This script wraps the steps required to locally build an rpm package
# based on the in tree rpm packaging (see invocation example bellow).
#
# After the build is finished the script will print out where the final
# artifacts were generated.
#
# Invocation:
# VERSION=<version> RELEASE=<release> [EXTRA_SOURCE_DIR=<path>] ./build-rpm.sh
#

PKGNAME="google-guest-agent"

if [ -z "${VERSION}" ]; then
   echo "VERSION environment variable is not set"
   exit 1
fi

if [ -z "${RELEASE}" ]; then
   echo "RELEASE environment variable is not set"
   exit 1
fi

BUILD_DIR=$(mktemp -d)
RPMBUILD_DIR="${BUILD_DIR}/rpmbuild"
mkdir -p "${RPMBUILD_DIR}"/{SOURCES,SPECS,BUILD,RPMS,SRPMS}

TARBALL="${PKGNAME}_${VERSION}.orig.tar.gz"

echo "Creating main source tarball: ${TARBALL}"
tar czvf "${RPMBUILD_DIR}/SOURCES/${TARBALL}" --exclude .git --exclude packaging \
  --transform "s/^\./${PKGNAME}-${VERSION}/" .

HAS_EXTRA_SOURCE=0
if [ -n "${EXTRA_SOURCE_DIR}" ] && [ -d "${EXTRA_SOURCE_DIR}" ]; then
  HAS_EXTRA_SOURCE=1
  EXTRA_TARBALL="${PKGNAME}_extra-${VERSION}.orig.tar.gz"
  echo "Creating extra source tarball: ${EXTRA_TARBALL} from ${EXTRA_SOURCE_DIR}"
  tar czvf "${RPMBUILD_DIR}/SOURCES/${EXTRA_TARBALL}" \
    --transform "s/^\./${PKGNAME}-extra-${VERSION}/" \
    -C "${EXTRA_SOURCE_DIR}" .
elif [ -n "${EXTRA_SOURCE_DIR}" ]; then
  echo "Warning: EXTRA_SOURCE_DIR was set to '${EXTRA_SOURCE_DIR}' but it is not a valid directory."
fi

echo "Running rpmbuild..."
rpmbuild -ba \
  --define "_topdir ${RPMBUILD_DIR}" \
  --define "_version ${VERSION}" \
  --define "_release ${RELEASE}" \
  --define "has_extra_source ${HAS_EXTRA_SOURCE}" \
  packaging/google-guest-agent.spec

echo "Package(s) built at: ${RPMBUILD_DIR}/RPMS"
