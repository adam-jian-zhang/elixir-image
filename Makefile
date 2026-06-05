include defaults.mk

DEV_ELIXIR_IMAGE:=$(PREFIX)/photon-elixir

DEV_ELIXIR_UBUNTU_IMAGE:=$(PREFIX)/ubuntu-elixir

BUILD_UBUNTU_TARGETS := $(addprefix build-elixir-ubuntu-image-,$(ELIXIR_VERSIONS))
PUSH_UBUNTU_TARGETS := $(addprefix push-elixir-ubuntu-image-,$(ELIXIR_VERSIONS))

BUILD_PHOTON_TARGETS := $(addprefix build-elixir-photon-image-,$(ELIXIR_VERSIONS))
PUSH_PHOTON_TARGETS  := $(addprefix push-elixir-photon-image-,$(ELIXIR_VERSIONS))

BUILDX_CMD = $(DOCKER) buildx build --builder $(BUILDER) --platform $(PLATFORMS) --build-arg BUILD_DATE=$(shell date -u +'%Y-%m-%dT%H:%M:%SZ')

all: $(BUILD_UBUNTU_TARGETS) $(PUSH_UBUNTU_TARGETS) \
     $(BUILD_PHOTON_TARGETS) $(PUSH_PHOTON_TARGETS)

build-elixir-ubuntu-images: $(BUILD_UBUNTU_TARGETS)
push-elixir-ubuntu-images: $(PUSH_UBUNTU_TARGETS)

build-elixir-photon-images: $(BUILD_PHOTON_TARGETS)
push-elixir-photon-images:  $(PUSH_PHOTON_TARGETS)

run-elixir-ubuntu-%:
	docker run -it $(DEV_ELIXIR_UBUNTU_IMAGE):v$* bash

build-elixir-ubuntu-image-%:
	$(BUILDX_CMD) \
		--build-arg ERLANG_VERSION=$(ERLANG_VERSION) \
		--build-arg ELIXIR_VERSION=$* \
		-f $(BUILD_PATH)/Dockerfile.ubuntu \
		-t $(DEV_ELIXIR_UBUNTU_IMAGE):v$* \
		-t $(DEV_ELIXIR_UBUNTU_IMAGE):latest \
		--push \
		$(BUILD_PATH)
	
push-elixir-ubuntu-image-%: build-elixir-ubuntu-image-%

run-elixir-photon-%:
	docker run -it $(DEV_ELIXIR_IMAGE):v$* bash

build-elixir-photon-image-%:
	$(BUILDX_CMD) \
		--build-arg ELIXIR_VERSION=$* \
		-f $(BUILD_PATH)/Dockerfile \
		-t $(DEV_ELIXIR_IMAGE):v$* \
		-t $(DEV_ELIXIR_IMAGE):latest \
		--push \
		$(BUILD_PATH)

push-elixir-photon-image-%: build-elixir-photon-image-%
