package protocoldata

import "embed"

//go:embed schemas/protocol/builds/*.yaml
var Files embed.FS
