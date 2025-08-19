package sendsse

import (
	"bufio"
	"bytes"
	"io"
	"strconv"
	"strings"
)

// Event represents a single SSE event
type Event struct {
	ID    string
	Event string
	Data  string
	Retry int64
}

// Parser handles parsing of SSE streams
type Parser struct {
	reader *bufio.Reader
}

// NewParser creates a new SSE parser from an io.Reader
func NewParser(r io.Reader) *Parser {
	return &Parser{
		reader: bufio.NewReader(r),
	}
}

// Next reads and returns the next event from the stream
// Returns nil, io.EOF when the stream ends
func (p *Parser) Next() (*Event, error) {
	inProgress := false
	var buffer bytes.Buffer

	for {
		line, err := p.reader.ReadBytes('\n')
		if err != nil {
			if err == io.EOF && inProgress {
				// Process the final event if we have one in progress
				return p.processEvent(buffer.String())
			}
			return nil, err
		}

		// Trim trailing \n or \r\n
		line = bytes.TrimRight(line, "\n\r")

		// Empty line marks the end of an event
		if len(line) == 0 {
			if inProgress {
				return p.processEvent(buffer.String())
			}
			continue
		}

		inProgress = true
		buffer.Write(line)
		buffer.WriteByte('\n')
	}
}

// processEvent parses the raw event data into an Event struct
func (p *Parser) processEvent(raw string) (*Event, error) {
	event := &Event{}
	scanner := bufio.NewScanner(strings.NewReader(raw))

	for scanner.Scan() {
		line := scanner.Text()
		if len(line) == 0 {
			continue
		}

		// Find the first colon
		colonIndex := strings.IndexByte(line, ':')
		if colonIndex == -1 {
			// Line with no colon is treated as field: line
			p.processField(event, line, line)
			continue
		}

		// If the first character is a colon, ignore it
		if colonIndex == 0 {
			continue
		}

		field := line[:colonIndex]
		var value string
		if len(line) > colonIndex+1 {
			// Skip first space after colon if present
			if line[colonIndex+1] == ' ' {
				value = line[colonIndex+2:]
			} else {
				value = line[colonIndex+1:]
			}
		}

		p.processField(event, field, value)
	}

	// If there's no explicit event type, it's a "message" event
	if event.Event == "" {
		event.Event = "message"
	}

	return event, nil
}

// processField handles a single field in the event
func (p *Parser) processField(event *Event, field, value string) {
	switch field {
	case "event":
		event.Event = value
	case "data":
		if event.Data != "" {
			event.Data += "\n"
		}
		event.Data += value
	case "id":
		event.ID = value
	case "retry":
		// Ignore invalid retry values
		if retry, err := strconv.ParseInt(value, 10, 64); err == nil {
			event.Retry = retry
		}
	}
}
