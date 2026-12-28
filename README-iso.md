# Generate an ISO from bluedev

## Prerequisites

- Install the BlueBuild CLI so that `bluebuild` is available.
- For `image` mode, the desired image must already be published to GHCR.
- For `recipe` mode, run the command from the repository root. A supported container builder such as Podman, Docker, or Buildah is required.

## Main Silverblue image

The main recipe is `recipes/recipe.yml` and publishes `ghcr.io/pmalmberg78/bluedev:latest`.

Generate an ISO from the published image:

```bash
cd /var/home/peter/DEVELOPMENT/bluedev
sudo bluebuild generate-iso \
  --iso-name bluedev.iso \
  image ghcr.io/pmalmberg78/bluedev:latest
```

Generate an ISO by building from the local recipe instead:

```bash
sudo bluebuild generate-iso \
  --iso-name bluedev.iso \
  recipe recipes/recipe.yml
```

## NVIDIA image

Use `recipes/recipe-nvidia.yml` for the NVIDIA variant. It publishes `ghcr.io/pmalmberg78/bluedev-nvidia:latest`; `ghcr.io/pmalmberg78/bluedev:latest` is the non-NVIDIA image.

Generate an ISO from the published NVIDIA image:

```bash
sudo bluebuild generate-iso \
  --iso-name bluedev-nvidia.iso \
  image ghcr.io/pmalmberg78/bluedev-nvidia:latest
```

Generate an ISO by building from the local NVIDIA recipe:

```bash
sudo bluebuild generate-iso \
  --iso-name bluedev-nvidia.iso \
  recipe recipes/recipe-nvidia.yml
```

`image` mode pulls the finished custom image from GHCR. `recipe` mode builds from the local recipe, but remote base images and modules can still be pulled. The NVIDIA recipe, for example, uses `ghcr.io/ublue-os/silverblue-main` and the NVIDIA `akmods` image from GHCR. These dependency pulls do not mean that the finished `bluedev` image is being used.

## GitHub Actions

The existing workflow builds both `recipe.yml` and `recipe-nvidia.yml`, but it does not generate an ISO. To produce an ISO through GitHub, add an NVIDIA-specific `generate-iso` step and upload the resulting ISO as a workflow artifact.

## Install the ISO

Write the generated ISO to a USB drive with Fedora Media Writer, boot the target machine from it, and complete the custom installer. After installation, run the Flatpak setup once:

```bash
/usr/local/bin/install-flatpaks.sh
```

For the NVIDIA variant, Secure Boot may require one-time MOK enrollment for the driver, or Secure Boot can be disabled.
