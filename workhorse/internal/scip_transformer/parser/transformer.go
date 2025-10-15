package parser

import (
	"archive/zip"
	"encoding/json"
	"fmt"

	scipb "github.com/sourcegraph/scip/bindings/go/scip"
)

// SerializedRange matches the GitLab frontend format (same as LSIF output)
type SerializedRange struct {
	StartLine      int32                 `json:"start_line"`
	StartChar      int32                 `json:"start_char"`
	EndLine        int32                 `json:"end_line,omitempty"`
	EndChar        int32                 `json:"end_char,omitempty"`
	DefinitionPath string                `json:"definition_path,omitempty"`
	Hover          json.RawMessage       `json:"hover,omitempty"`
	References     []SerializedReference `json:"references,omitempty"`
}

// SerializedReference represents a reference to a symbol
type SerializedReference struct {
	Path string `json:"path"`
	Line int32  `json:"line"`
}

// Definition represents a symbol definition location
type Definition struct {
	Path string
	Line int32
}

func (p *Parser) transformDocuments(zw *zip.Writer) error {
	// Build symbol → definition map (first pass)
	symbolDefs := p.buildDefinitionMap()

	// Build symbol → references map (first pass)
	symbolRefs := p.buildReferenceMap()

	// Process each document
	for _, doc := range p.Index.Documents {
		filePath := "lsif/" + doc.RelativePath + ".json"

		f, err := zw.Create(filePath)
		if err != nil {
			return err
		}

		ranges := p.extractRanges(doc, symbolDefs, symbolRefs)

		if err := json.NewEncoder(f).Encode(ranges); err != nil {
			return fmt.Errorf("failed to encode ranges for %s: %w", doc.RelativePath, err)
		}
	}

	return nil
}

func (p *Parser) buildDefinitionMap() map[string]*Definition {
	defs := make(map[string]*Definition)

	for _, doc := range p.Index.Documents {
		for _, occ := range doc.Occurrences {
			// Check if this occurrence is a definition
			if occ.SymbolRoles&int32(scipb.SymbolRole_Definition) != 0 {
				defs[occ.Symbol] = &Definition{
					Path: doc.RelativePath,
					Line: extractLine(occ.Range),
				}
			}
		}
	}

	return defs
}

func (p *Parser) buildReferenceMap() map[string][]SerializedReference {
	refs := make(map[string][]SerializedReference)

	for _, doc := range p.Index.Documents {
		for _, occ := range doc.Occurrences {
			// Skip definitions, only track references
			if occ.SymbolRoles&int32(scipb.SymbolRole_Definition) == 0 {
				refs[occ.Symbol] = append(refs[occ.Symbol], SerializedReference{
					Path: doc.RelativePath,
					Line: extractLine(occ.Range),
				})
			}
		}
	}

	return refs
}

func (p *Parser) extractRanges(
	doc *scipb.Document,
	defs map[string]*Definition,
	refs map[string][]SerializedReference,
) []SerializedRange {
	var ranges []SerializedRange

	for _, occ := range doc.Occurrences {
		startLine, startChar, endLine, endChar := parseRange(occ.Range)

		sr := SerializedRange{
			StartLine: startLine,
			StartChar: startChar,
			EndLine:   endLine,
			EndChar:   endChar,
		}

		// Add definition path
		if def, ok := defs[occ.Symbol]; ok {
			sr.DefinitionPath = fmt.Sprintf("%s#L%d", def.Path, def.Line)
		}

		// Add hover information
		if symbolInfo := p.findSymbolInfo(occ.Symbol); symbolInfo != nil {
			sr.Hover = formatHover(symbolInfo)
		}

		// Add references (but not to definitions themselves)
		if occ.SymbolRoles&int32(scipb.SymbolRole_Definition) == 0 {
			if occRefs, ok := refs[occ.Symbol]; ok {
				sr.References = occRefs
			}
		}

		ranges = append(ranges, sr)
	}

	return ranges
}

// parseRange converts SCIP's []int32 range format to individual fields
// SCIP range format: [startLine, startChar, endLine, endChar]
func parseRange(r []int32) (startLine, startChar, endLine, endChar int32) {
	if len(r) >= 3 {
		startLine = r[0]
		startChar = r[1]
		endLine = r[2]

		if len(r) >= 4 {
			endChar = r[3]
		} else {
			endChar = startChar // Single character range
		}
	}
	return
}

func extractLine(r []int32) int32 {
	if len(r) > 0 {
		return r[0] + 1 // SCIP is 0-indexed, GitLab uses 1-indexed
	}
	return 0
}

func (p *Parser) findSymbolInfo(symbol string) *scipb.SymbolInformation {
	for _, symInfo := range p.Index.ExternalSymbols {
		if symInfo.Symbol == symbol {
			return symInfo
		}
	}
	return nil
}

func formatHover(symInfo *scipb.SymbolInformation) json.RawMessage {
	// Convert SCIP documentation to GitLab hover format
	// This matches the format expected by frontend (see popover.vue)
	hover := []map[string]interface{}{
		{
			"value": joinDocumentation(symInfo.Documentation),
		},
	}

	data, _ := json.Marshal(hover)
	return json.RawMessage(data)
}

func joinDocumentation(docs []string) string {
	result := ""
	for _, doc := range docs {
		if result != "" {
			result += "\n"
		}
		result += doc
	}
	return result
}
