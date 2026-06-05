DOCKER ?= docker
BUILD_PATH ?= .
PREFIX ?= adamzhang
ERLANG_VERSION ?= 27.3.4.12
ELIXIR_VERSIONS ?= 1.18.4-otp-27 1.19.5-otp-27
PLATFORMS ?= linux/amd64,linux/arm64
BUILDER ?= multi-arch-builder
