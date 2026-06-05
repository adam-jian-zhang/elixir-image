# elixir-photon-image

This project builds Elixir Docker images in two flavours:

- **Photon-based** — VMware Photon OS 5.0, installs Erlang via `tdnf` and builds Elixir from source
- **Ubuntu-based** — Ubuntu 26.04, installs Erlang and Elixir via `mise`

Both flavours support building multiple Elixir versions defined by `ELIXIR_VERSIONS` in `defaults.mk`.

## Image locations

| Flavour | Docker Hub |
|---------|-----------|
| Photon  | [adamzhang/photon-elixir](https://hub.docker.com/repository/docker/adamzhang/photon-elixir) |
| Ubuntu  | [adamzhang/ubuntu-elixir](https://hub.docker.com/repository/docker/adamzhang/ubuntu-elixir) |

## Configuration

Key variables in `defaults.mk` (override on the `make` command line as needed):

| Variable | Default | Description |
|----------|---------|-------------|
| `ELIXIR_VERSIONS` | `1.18.4-otp-27 1.19.5-otp-27` | Space-separated list of versions to build |
| `ERLANG_VERSION` | `27.3.4.12` | Erlang version (ubuntu builds only) |
| `PREFIX` | `adamzhang` | Docker Hub username / registry prefix |
| `PLATFORMS` | `linux/amd64,linux/arm64` | Target architectures for Docker Buildx |
| `BUILDER` | `multi-arch-builder` | The Docker Buildx builder instance to use |

## Multi-Architecture Support

This project uses Docker Buildx to build multi-architecture images for `linux/amd64` and `linux/arm64`. 

**Prerequisites**: Before running the build commands, you must ensure a Buildx builder instance is created and active. You can set this up by running:
```bash
docker buildx create --use --name multi-arch-builder
docker buildx inspect --bootstrap
```

**Using a Proxy**: If you are behind a corporate proxy and need the builder to route traffic through it (e.g., for pulling base images or downloading packages), you can pass the proxy environment variables when creating the builder. It is best practice to provide both lowercase and uppercase variants to ensure all tools recognize them:
```bash
docker buildx create --use --name multi-arch-builder \
  --driver docker-container \
  --driver-opt network=host \
  --driver-opt env.http_proxy=http://your-proxy.example.com:8080 \
  --driver-opt env.https_proxy=http://your-proxy.example.com:8080 \
  --driver-opt "env.no_proxy=localhost,127.0.0.1,.example.com" \
  --driver-opt env.HTTP_PROXY=http://your-proxy.example.com:8080 \
  --driver-opt env.HTTPS_PROXY=http://your-proxy.example.com:8080 \
  --driver-opt "env.NO_PROXY=localhost,127.0.0.1,.example.com"
docker buildx inspect --bootstrap
```

## Building on an Apple Silicon (M-Series) Mac VM

If you are developing inside a Linux VM on an Apple Silicon Mac, your native architecture is `arm64`. Building multi-architecture images from this environment can be done in two ways:

### Method 1: Single Builder (QEMU Emulation)
This is the simplest method. The `linux/arm64` image builds natively (very fast), and the `linux/amd64` image is built using QEMU emulation. 

*Note: The AMD64 build is emulated, but because `mise` downloads pre-compiled Erlang/Elixir binaries for AMD64, it avoids heavy compilation and performs reasonably well.*

```bash
# 1. Install QEMU emulators (if not already installed)
docker run --privileged --rm tonistiigi/binfmt --install all

# 2. Create and use a local builder
docker buildx create --use --name multi-arch-builder --driver docker-container

# 3. Bootstrap the builder
docker buildx inspect --bootstrap
```

### Method 2: Cluster Builder (Native Speeds)
For the absolute fastest build times, you can create a cluster builder. Your local Mac VM handles the `arm64` builds natively, and a remote AMD64 machine (e.g., an EC2 instance or local PC) handles the `amd64` builds natively over SSH.

```bash
# 1. Create the builder using your local Mac VM for arm64
docker buildx create --use --name multi-arch-builder --node local-arm64 --platform linux/arm64

# 2. Append a remote AMD64 machine (requires passwordless SSH access)
docker buildx create --append --name multi-arch-builder --node remote-amd64 ssh://user@amd64-machine-ip --platform linux/amd64

# 3. Bootstrap the cluster
docker buildx inspect --bootstrap
```

## Building

### Photon images

```bash
# Build all versions defined in ELIXIR_VERSIONS
make build-elixir-photon-images

# Build a single specific version
make build-elixir-photon-image-1.18.4-otp-27

# Push all versions
make push-elixir-photon-images

# Push a single specific version
make push-elixir-photon-image-1.18.4-otp-27
```

### Ubuntu images

```bash
# Build all versions defined in ELIXIR_VERSIONS
make build-elixir-ubuntu-images

# Build a single specific version
make build-elixir-ubuntu-image-1.18.4-otp-27

# Push all versions
make push-elixir-ubuntu-images

# Push a single specific version
make push-elixir-ubuntu-image-1.18.4-otp-27
```

### Build everything (all flavours, all versions)

```bash
make all
```

## Running

```bash
# Photon
docker run -it adamzhang/photon-elixir:v1.18.4-otp-27 bash
make run-elixir-photon-1.18.4-otp-27

# Ubuntu
docker run -it adamzhang/ubuntu-elixir:v1.18.4-otp-27 bash
make run-elixir-ubuntu-1.18.4-otp-27
```

## Image tags

Each built image is tagged with the full Elixir version prefixed by `v` (e.g. `v1.18.4-otp-27`) and additionally tagged as `latest`.
