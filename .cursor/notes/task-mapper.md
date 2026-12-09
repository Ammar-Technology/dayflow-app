# TaskMapper notes

## Partial updates later

When implementing `update(title: ...)` (or any field-only change):

- Prefer `TasksCompanion` with `Value.absent()` for untouched columns.
- Do not overwrite other fields by writing a full `TaskRow` by mistake.

`TaskRow` / `toDataBase` is fine for full writes (insert / restore full task).
`TasksCompanion` is better for partial updates.
