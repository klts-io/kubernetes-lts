#!/usr/bin/env bash

set -o errexit
set -o nounset
set -o pipefail

source "kit/helper.sh"
cd "${WORKDIR}"

REGISTRY=${REGISTRY:-}
TAG=$(helper::workdir::version)

if [[ -z "${REGISTRY}" ]]; then
    echo "REGISTRY is required"
    exit 1
fi

if [[ "${REGISTRY}" != ghcr.io/* ]]; then
    echo "REGISTRY must target ghcr.io, got: ${REGISTRY}"
    exit 1
fi

DOCKER_CLI_EXPERIMENTAL=enabled

docker images --format '{{.Repository}}:{{.Tag}}'

echo "REGISTRY: ${REGISTRY}"
echo "TAG:      ${TAG}"

# Use --format. Newer Docker prints a table whose second column is the image ID,
# so `docker images | awk '{print $1":"$2}'` no longer yields repository:tag.
IMAGES=$(docker images --format '{{.Repository}}:{{.Tag}}' | grep -E "^${REGISTRY}/" | grep -E ":${TAG}$" || :)
echo "IMAGES:   ${IMAGES}"

if [[ -z "${IMAGES}" ]]; then
    echo "No images found for ${REGISTRY} tag ${TAG}"
    exit 1
fi

declare -A IMAGE_ARCH=()

for image in ${IMAGES}; do
    name_arch_tag="${image##*/}"
    tag="${name_arch_tag##*:}"
    name_arch="${name_arch_tag%:*}"
    name="${name_arch%-*}"
    arch="${name_arch##*-}"

    if [[ -v "IMAGE_ARCH[${name}]" ]]; then
        IMAGE_ARCH["${name}"]+=" ${arch}"
    else
        IMAGE_ARCH["${name}"]="${arch}"
    fi
done

OS="linux"

for name in ${!IMAGE_ARCH[@]}; do
    echo "+++ Creating manifest image ${REGISTRY}/${name}:${tag}"

    echo "+++ Pushing images"
    manifests=""
    for arch in ${IMAGE_ARCH[${name}]}; do
        docker tag "${REGISTRY}/${name}-${arch}:${TAG}" "${REGISTRY}/${name}:${TAG}__${arch}_${OS}"
        docker push "${REGISTRY}/${name}:${TAG}__${arch}_${OS}"
        manifests+=" ${REGISTRY}/${name}:${TAG}__${arch}_${OS}"
    done

    echo "+++ Creating manifest"
    # imagetools accepts single-platform manifests and manifest lists.
    # docker manifest create fails when a per-arch tag is already a list.
    docker buildx imagetools create -t "${REGISTRY}/${name}:${TAG}" ${manifests}
done
