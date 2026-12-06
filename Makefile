PROTOCOL_BUILD ?= 96477
SCHEMA_SOURCE := schemas/protocol/builds
SCHEMA_EMBED := internal/protocoldata/$(SCHEMA_SOURCE)

.PHONY: generate sync-schemas test build

generate:
	kaitai-struct-compiler -t go --go-package formats --outdir internal schemas/formats/mpq.ksy schemas/formats/storm_value.ksy schemas/formats/attributes_events.ksy
	python3 schemas/tools/export_protocol.py https://raw.githubusercontent.com/Blizzard/heroprotocol/master/heroprotocol/versions/protocol$(PROTOCOL_BUILD).py $(SCHEMA_SOURCE)/$(PROTOCOL_BUILD).yaml
	$(MAKE) sync-schemas

sync-schemas:
	@set -- $(SCHEMA_SOURCE)/*.yaml; test -f "$$1" || { echo 'No YAML schemas found. Run git submodule update --init schemas.' >&2; exit 1; }
	mkdir -p $(SCHEMA_EMBED)
	rsync -r --delete --include='/*.yaml' --exclude='*' $(SCHEMA_SOURCE)/ $(SCHEMA_EMBED)/

test:
	go test ./...

build:
	go build ./cmd/hotsreplay
