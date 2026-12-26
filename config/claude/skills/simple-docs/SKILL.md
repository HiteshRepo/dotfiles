---
name: simple-docs
description: How to write any document meant for other people to read — wiki or Confluence pages, design docs, architecture views, user stories, requirements, decision records, shared write-ups. Use before writing or editing such a doc, and when converting notes into one. Keeps docs short, scannable and plain.
---

# Simple Docs

Write docs that a busy reader can scan in a minute. Short lines, tables, plain words. Default to less.

## Shape

- **Lead with a table** when the content has actors, options or comparisons. Example: `Actor | Can | Cannot`.
- **Group under short headings** named after features or topics, not after process steps.
- **Bullets, not paragraphs.** Use noun phrases or short imperatives ("Add a reason", "Export as ZIP"), not full sentences.
- **One idea per line.** Aim for 12 words or fewer per bullet.
- **No "why" by default.** If a reason matters, put it in a short "Choices" list at the end, one line each.
- **Cut what doesn't change what the reader does or decides.** Background, history and alternatives go unless asked for.
- **Nest at most one level.** If a list needs a third level, split it into a table or a new heading.

## Wording

- Plain everyday words. Keep the real domain terms, and explain them simply if needed.
- No metaphors, analogies or role-play vocabulary.
- No method or framework labels (modelling-method names, "Level 1/2"). Name a section by what it shows.
- Use the project's existing terms for scope or priority. Don't mix schemes (e.g. phase labels and priority labels).
- Mark status as "Proposed" or "Open". Never by author.
- Same word for the same thing throughout. No synonyms for variety.

## Leave out

- People's names and who said or suggested what.
- Meeting dates, meeting names and links to meeting notes.
- Internal IDs the reader hasn't seen (question numbers, ticket shorthand). Say the point in words.
- How a decision was reached. State the result as a fact.

## Templates

### Stories or capabilities

```
| Actor | Can | Cannot |
|---|---|---|
| <actor> | <capability>; <capability> | <limit> |

## <Feature>
- <capability>
- <capability>

## <Feature>
- <capability>
```

### Design or architecture view

```
> Proposed. <one line: what this view shows>

**Scope:** <one line>

<diagram>

**Key:**
- <colour or shape>: <meaning>

| Piece | What it does |
|---|---|

## Choices
1. **<choice>.** <one line>

**Still open:** <short list>
```

## Diagrams

- Hand-placed layout. No crossing lines; move boxes until lines don't cross.
- White background, so they read the same in light and dark mode.
- A small tag on each box for its kind (person, system, store), not a line of bracketed text.
- The key as bullets under the diagram, not inside it.
- Label arrows with a few words of what flows.

## Check before sharing

- Search the text for names, dates, internal IDs and mixed scope terms. Remove them.
- Read each bullet: can it be shorter? Can two merge?
- Read each section: would the reader miss it? If not, cut it.
- Does a table say it better than the list? Use the table.
