# API Documentation

Complete API reference for the Unison Notes Backend.

## Base URL

```
http://localhost:8080
```

## Response Format

All responses are in JSON format with appropriate HTTP status codes.

### Success Response

```json
{
  "id": "note-123",
  "title": "Example Note",
  "content": "Note content",
  "tags": ["tag1", "tag2"],
  "createdAt": 1699564800,
  "updatedAt": 1699564800
}
```

### Error Response

```json
{
  "error": "error_code",
  "message": "Human-readable error message"
}
```

## Status Codes

| Code | Meaning |
|------|---------|
| 200 | OK - Request succeeded |
| 201 | Created - Resource created successfully |
| 204 | No Content - Request succeeded, no response body |
| 400 | Bad Request - Invalid request format |
| 404 | Not Found - Resource not found |
| 500 | Internal Server Error - Server error |

## Endpoints

### Create Note

Create a new note.

**Request:**

```http
POST /notes
Content-Type: application/json
```

```json
{
  "title": "Note Title",
  "content": "Note content goes here",
  "tags": ["tag1", "tag2"]
}
```

**Parameters:**

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| title | string | Yes | The note title |
| content | string | Yes | The note content |
| tags | array[string] | Yes | List of tags (can be empty array) |

**Response:**

```http
HTTP/1.1 201 Created
Content-Type: application/json
```

```json
{
  "id": "note-abc123",
  "title": "Note Title",
  "content": "Note content goes here",
  "tags": ["tag1", "tag2"],
  "createdAt": 1699564800,
  "updatedAt": 1699564800
}
```

**Example:**

```bash
curl -X POST http://localhost:8080/notes \
  -H "Content-Type: application/json" \
  -d '{
    "title": "Shopping List",
    "content": "Milk, Eggs, Bread",
    "tags": ["personal", "todo"]
  }'
```

---

### Get Note

Retrieve a specific note by ID.

**Request:**

```http
GET /notes/:id
```

**URL Parameters:**

| Parameter | Type | Description |
|-----------|------|-------------|
| id | string | The note ID |

**Response:**

```http
HTTP/1.1 200 OK
Content-Type: application/json
```

```json
{
  "id": "note-abc123",
  "title": "Note Title",
  "content": "Note content",
  "tags": ["tag1"],
  "createdAt": 1699564800,
  "updatedAt": 1699564800
}
```

**Error Response:**

```http
HTTP/1.1 404 Not Found
Content-Type: application/json
```

```json
{
  "error": "not_found",
  "message": "Note not found"
}
```

**Example:**

```bash
curl http://localhost:8080/notes/note-abc123
```

---

### List Notes

Retrieve all notes.

**Request:**

```http
GET /notes
```

**Response:**

```http
HTTP/1.1 200 OK
Content-Type: application/json
```

```json
[
  {
    "id": "note-1",
    "title": "First Note",
    "content": "Content 1",
    "tags": ["tag1"],
    "createdAt": 1699564800,
    "updatedAt": 1699564800
  },
  {
    "id": "note-2",
    "title": "Second Note",
    "content": "Content 2",
    "tags": ["tag2"],
    "createdAt": 1699564900,
    "updatedAt": 1699564900
  }
]
```

**Empty Response:**

```json
[]
```

**Example:**

```bash
curl http://localhost:8080/notes
```

---

### Update Note

Update an existing note. All fields are optional - only provided fields will be updated.

**Request:**

```http
PUT /notes/:id
Content-Type: application/json
```

```json
{
  "title": "Updated Title",
  "content": "Updated content",
  "tags": ["new-tag"]
}
```

**URL Parameters:**

| Parameter | Type | Description |
|-----------|------|-------------|
| id | string | The note ID |

**Body Parameters:**

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| title | string | No | New title (omit to keep current) |
| content | string | No | New content (omit to keep current) |
| tags | array[string] | No | New tags (omit to keep current) |

**Response:**

```http
HTTP/1.1 200 OK
Content-Type: application/json
```

```json
{
  "id": "note-abc123",
  "title": "Updated Title",
  "content": "Updated content",
  "tags": ["new-tag"],
  "createdAt": 1699564800,
  "updatedAt": 1699568400
}
```

**Error Response:**

```http
HTTP/1.1 404 Not Found
Content-Type: application/json
```

```json
{
  "error": "not_found",
  "message": "Note not found"
}
```

**Examples:**

Update only title:
```bash
curl -X PUT http://localhost:8080/notes/note-abc123 \
  -H "Content-Type: application/json" \
  -d '{"title": "New Title"}'
```

Update only tags:
```bash
curl -X PUT http://localhost:8080/notes/note-abc123 \
  -H "Content-Type: application/json" \
  -d '{"tags": ["urgent", "work"]}'
```

Update multiple fields:
```bash
curl -X PUT http://localhost:8080/notes/note-abc123 \
  -H "Content-Type: application/json" \
  -d '{
    "title": "Updated Title",
    "content": "Updated content",
    "tags": ["tag1", "tag2"]
  }'
```

---

### Delete Note

Delete a note permanently.

**Request:**

```http
DELETE /notes/:id
```

**URL Parameters:**

| Parameter | Type | Description |
|-----------|------|-------------|
| id | string | The note ID |

**Response:**

```http
HTTP/1.1 204 No Content
```

**Error Response:**

```http
HTTP/1.1 404 Not Found
Content-Type: application/json
```

```json
{
  "error": "not_found",
  "message": "Note not found"
}
```

**Example:**

```bash
curl -X DELETE http://localhost:8080/notes/note-abc123
```

---

### Search by Tag

Find all notes with a specific tag.

**Request:**

```http
GET /notes/search/tag/:tag
```

**URL Parameters:**

| Parameter | Type | Description |
|-----------|------|-------------|
| tag | string | The tag to search for |

**Response:**

```http
HTTP/1.1 200 OK
Content-Type: application/json
```

```json
[
  {
    "id": "note-1",
    "title": "Note with tag",
    "content": "Content",
    "tags": ["work", "important"],
    "createdAt": 1699564800,
    "updatedAt": 1699564800
  }
]
```

**Empty Result:**

```json
[]
```

**Example:**

```bash
curl http://localhost:8080/notes/search/tag/work
```

---

### Search by Text

Find all notes containing specific text in title or content.

**Request:**

```http
GET /notes/search/text/:query
```

**URL Parameters:**

| Parameter | Type | Description |
|-----------|------|-------------|
| query | string | The text to search for |

**Response:**

```http
HTTP/1.1 200 OK
Content-Type: application/json
```

```json
[
  {
    "id": "note-1",
    "title": "Meeting notes",
    "content": "Discuss project timeline",
    "tags": ["work"],
    "createdAt": 1699564800,
    "updatedAt": 1699564800
  }
]
```

**Empty Result:**

```json
[]
```

**Example:**

```bash
curl http://localhost:8080/notes/search/text/meeting
```

---

### Get All Tags

Retrieve all unique tags used across all notes.

**Request:**

```http
GET /tags
```

**Response:**

```http
HTTP/1.1 200 OK
Content-Type: application/json
```

```json
["work", "personal", "urgent", "todo", "ideas"]
```

**Empty Result:**

```json
[]
```

**Example:**

```bash
curl http://localhost:8080/tags
```

---

### Get Statistics

Get statistics about notes and tags.

**Request:**

```http
GET /stats
```

**Response:**

```http
HTTP/1.1 200 OK
Content-Type: application/json
```

```json
{
  "totalNotes": 42,
  "totalTags": 15
}
```

**Example:**

```bash
curl http://localhost:8080/stats
```

---

## Common Patterns

### Creating a Note with Multiple Tags

```bash
curl -X POST http://localhost:8080/notes \
  -H "Content-Type: application/json" \
  -d '{
    "title": "Project Meeting",
    "content": "Discuss Q4 goals and team assignments",
    "tags": ["work", "meeting", "planning", "Q4"]
  }'
```

### Updating Tags Only

```bash
# Add "urgent" tag to existing note
curl -X PUT http://localhost:8080/notes/note-123 \
  -H "Content-Type: application/json" \
  -d '{
    "tags": ["work", "meeting", "planning", "Q4", "urgent"]
  }'
```

### Finding All Work-Related Notes

```bash
curl http://localhost:8080/notes/search/tag/work
```

### Finding Notes About a Project

```bash
curl http://localhost:8080/notes/search/text/project
```

### Workflow: Create, Update, Search, Delete

```bash
# 1. Create a note
NOTE_ID=$(curl -X POST http://localhost:8080/notes \
  -H "Content-Type: application/json" \
  -d '{"title":"Test","content":"Content","tags":["test"]}' \
  | jq -r '.id')

# 2. Update it
curl -X PUT http://localhost:8080/notes/$NOTE_ID \
  -H "Content-Type: application/json" \
  -d '{"title":"Updated Test"}'

# 3. Search for it
curl http://localhost:8080/notes/search/tag/test

# 4. Delete it
curl -X DELETE http://localhost:8080/notes/$NOTE_ID
```

## Rate Limits

Currently no rate limiting is implemented. In production, consider:

- Per-IP rate limits
- Per-user rate limits (with authentication)
- Bulk operation limits

## Error Handling

All errors follow a consistent format:

```json
{
  "error": "error_code",
  "message": "Human-readable description"
}
```

### Error Codes

| Code | Description |
|------|-------------|
| `not_found` | Resource doesn't exist |
| `bad_request` | Invalid request format or parameters |
| `internal_error` | Server encountered an error |

## Data Limits

Current implementation limits:

- **Title**: No hard limit (recommended < 200 characters)
- **Content**: No hard limit (tested up to 100KB)
- **Tags**: No hard limit (tested up to 100 tags per note)
- **Tag length**: No hard limit (recommended < 50 characters)

## Timestamps

All timestamps are Unix timestamps (seconds since epoch):

```json
{
  "createdAt": 1699564800,  // November 9, 2023, 8:00:00 PM UTC
  "updatedAt": 1699568400   // November 9, 2023, 9:00:00 PM UTC
}
```

Convert to human-readable format:

```javascript
new Date(timestamp * 1000).toISOString()
// "2023-11-09T20:00:00.000Z"
```

## Best Practices

### 1. Always Handle Errors

```javascript
fetch('/notes/123')
  .then(response => {
    if (!response.ok) {
      throw new Error('Note not found');
    }
    return response.json();
  })
  .then(note => console.log(note))
  .catch(error => console.error(error));
```

### 2. Use Partial Updates

Only send fields you want to change:

```javascript
// Good - only update what changed
PUT /notes/123 { "tags": ["new-tag"] }

// Wasteful - sending unchanged data
PUT /notes/123 {
  "title": "Same Title",
  "content": "Same Content",
  "tags": ["new-tag"]
}
```

### 3. Tag Consistency

Use consistent tag names:
- Lowercase: `work` not `Work`
- No spaces: `project-alpha` not `project alpha`
- Descriptive: `q4-planning` not `misc`

### 4. Search Optimization

For complex searches, combine client-side filtering:

```javascript
// Get all work notes
const workNotes = await fetch('/notes/search/tag/work').then(r => r.json());

// Filter further on client
const urgentWork = workNotes.filter(note =>
  note.tags.includes('urgent')
);
```

## Versioning

Current API version: **1.0**

Future versions will maintain backwards compatibility or use versioned endpoints:
- `/v1/notes`
- `/v2/notes`

---

For implementation details, see the [main README](README.md).
