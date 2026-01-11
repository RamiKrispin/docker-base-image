#!/usr/bin/env bash
set -euo pipefail

echo "Build the docker"

CONFIG_FILE="config.yaml"

# Load variables from YAML
user_name=$(yq '.user_name' "$CONFIG_FILE")
image_label=$(yq '.image_label' "$CONFIG_FILE")
r_major=$(yq '.r_major' "$CONFIG_FILE")
r_minor=$(yq '.r_minor' "$CONFIG_FILE")
r_patch=$(yq '.r_patch' "$CONFIG_FILE")
quarto_ver=$(yq '.quarto_ver' "$CONFIG_FILE")
python_ver=$(yq '.python_ver' "$CONFIG_FILE")
venv_name=$(yq '.venv_name' "$CONFIG_FILE")
tag=$(yq '.tag' "$CONFIG_FILE")
docker_file=$(yq '.docker_file' "$CONFIG_FILE")

ver=${r_major}.${r_minor}.${r_patch}
image_name=$user_name/$image_label-$ver:$tag

echo "Image name: $image_name"

# Build
docker build . \
  -f $docker_file --progress=plain \
  --platform linux/amd64,linux/arm64 \
  --build-arg PYTHON_VER=$python_ver \
  --build-arg R_VERSION_MAJOR=$r_major \
  --build-arg R_VERSION_MINOR=$r_minor \
  --build-arg R_VERSION_PATCH=$r_patch \
  --build-arg QUARTO_VERSION=$quarto_ver \
  --build-arg VENV_NAME=$venv_name \
   -t $image_name


if [[ $? = 0 ]] ; then
echo "Pushing docker..."
docker push $image_name
else
echo "Docker build failed"
fi