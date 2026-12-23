# Comments on [The garden’s hours](./page.md)

> [!NOTE]
> **Not binding.** How a program reads the words, and why.
> Only the words in [page.md](./page.md) are binding,
> and where these comments say otherwise, page.md governs.

## The garden’s hours

### How it is read

Someone may be in the garden at that hour only if at least one of these is true:

- (i) they are a garden member;
- (ii) the hour, on a 24-hour clock is less than 21.

### Purpose

The garden closes at night, except to its members.

### Examples

- **A visitor at 6 pm**: They are not a garden member and the hour,
  on a 24-hour clock is 18. The answer is yes.
- **A member watering at 10 pm**: They are a garden member and the hour,
  on a 24-hour clock is 22. The answer is yes.
- **A visitor at 9:30 pm**: They are not a garden member and the hour,
  on a 24-hour clock is 21.5. The answer is no.
