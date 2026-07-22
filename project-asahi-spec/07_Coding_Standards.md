# GDScript Coding Standards

## Code rules

- Use `class_name` for reusable components/resources.
- Type exported and public state. Prefer `StringName` for stable IDs.
- One script has one clear responsibility; favor composition over inheritance.
- Keep `_ready()` for wiring, not for complex logic. Keep `process` functions small.
- Avoid hard-coded node paths across scenes; inject dependencies, use groups sparingly, or expose `NodePath` when needed.
- Avoid global access from leaf components. A component emits a signal; its owner decides what it means.
- Do not use `get_tree().get_first_node_in_group()` as a general service locator.
- New user-facing functionality needs a minimal failure state and debug logging during development.

## Style

```gdscript
class_name MoneyWallet
extends Node

signal changed(new_amount: int, delta: int)

var amount: int = 0

func add(value: int) -> void:
    if value <= 0:
        return
    amount += value
    changed.emit(amount, value)
```

Use early returns, short methods, comments for *why*, not what. Do not use a pattern merely because it sounds enterprise-grade.

## Testing and debugging

- Test save/load whenever state shape changes.
- Add debug commands or a development panel for money, time, job completion, and scene spawn.
- For pure logic (rewards, job eligibility, migrations), write lightweight automated tests when the chosen test setup is available.
- Before committing, run the game, check the Output panel, and resolve new errors/warnings.
