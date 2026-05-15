include defaults.mk

ELIXIR_IMAGE:= $(PREFIX)/photon-elixir:$(ELIXIR_IMAGE_TAG)
DEV_ELIXIR_IMAGE:=$(PREFIX)/photon-elixir

DEV_ELIXIR_UBUNTU_IMAGE:=$(PREFIX)/ubuntu-elixir

BUILD_UBUNTU_TARGETS := $(addprefix build-elixir-ubuntu-image-,$(ELIXIR_VERSIONS))
PUSH_UBUNTU_TARGETS := $(addprefix push-elixir-ubuntu-image-,$(ELIXIR_VERSIONS))

all: build-elixir-image push-elixir-image $(BUILD_UBUNTU_TARGETS) $(PUSH_UBUNTU_TARGETS)

run-elixir:
	docker run -it $(DEV_ELIXIR_IMAGE):$(ELIXIR_IMAGE_TAG) bash

build-elixir-image:
	$(DOCKER) build --build-arg BUILD_DATE=$(shell date -u +'%Y-%m-%dT%H:%M:%SZ') -f $(BUILD_PATH)/Dockerfile -t $(ELIXIR_IMAGE) -t $(DEV_ELIXIR_IMAGE):latest $(BUILD_PATH) 
	
push-elixir-image:
	$(DOCKER) push $(ELIXIR_IMAGE)
	$(DOCKER) push $(DEV_ELIXIR_IMAGE):latest

build-elixir-ubuntu-images: $(BUILD_UBUNTU_TARGETS)
push-elixir-ubuntu-images: $(PUSH_UBUNTU_TARGETS)

run-elixir-ubuntu-%:
	docker run -it $(DEV_ELIXIR_UBUNTU_IMAGE):v$* bash

build-elixir-ubuntu-image-%:
	$(DOCKER) build --build-arg BUILD_DATE=$(shell date -u +'%Y-%m-%dT%H:%M:%SZ') --build-arg ERLANG_VERSION=$(ERLANG_VERSION) --build-arg ELIXIR_VERSION=$* -f $(BUILD_PATH)/Dockerfile.ubuntu -t $(DEV_ELIXIR_UBUNTU_IMAGE):v$* -t $(DEV_ELIXIR_UBUNTU_IMAGE):latest $(BUILD_PATH) 
	
push-elixir-ubuntu-image-%:
	$(DOCKER) push $(DEV_ELIXIR_UBUNTU_IMAGE):v$*
	$(DOCKER) push $(DEV_ELIXIR_UBUNTU_IMAGE):latest
