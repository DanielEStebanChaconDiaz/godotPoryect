# Napkin Runbook

## Curation Rules
- Re-prioritizar en cada lectura.
- Solo notas recurrentes y de alto valor.
- Máx. 10 ítems por categoría.
- Cada ítem incluye fecha + "Do instead".

---

## Ejecución y Validación (Prioridad Máxima)

1. **[2026-05-21] Indentación mezclada (tabs + espacios) en el mismo archivo .gd → parse error**
   Do instead: usar SOLO tabs en todo el archivo. Revisarlo si se copian fragmentos de otras fuentes.

2. **[2026-05-21] `_end_attack()` no debe llamar a `transition_to()` — causa recursión infinita**
   Do instead: `_end_attack()` solo limpia recursos (hitbox). La transición a IDLE la hace `_handle_timers` → `state_machine.transition_to(State.IDLE)`. `_exit_state(ATTACKING)` llama `_end_attack()` que ya no transitiona.

3. **[2026-05-21] `change_scene()` en `_ready()` destruye el árbol mientras se inicializa**
   Do instead: `GameManager.change_scene.call_deferred(path)` siempre que el cambio de escena se origine desde `_ready()` de un nodo.

4. **[2026-05-21] No combinar `@onready var x = $Nodo` con creación programática del mismo nodo en `_ready()`**
   Do instead: si el nodo se instancia con `SomeClass.new(args)` y `add_child()`, declarar `var x: SomeClass` (sin `@onready` ni ruta `$`).

---

## Comportamiento de Dominio / Guardarraíles

1. **[2026-05-21] La habilidad de nacimiento solo se debe sortear UNA vez (en BirthSkillReveal)**
   Do instead: `CharacterCreationManager.apply_creation_to_player()` lee `BirthSkillSystem.player_birth_skill`; solo llama `roll_birth_skill()` si aún es `null` (modo sin UI / tests).

2. **[2026-05-21] El dodge roll no debe bloquearse por el cooldown de ataque**
   Do instead: `_process_roll_input()` sin condición `_can_attack`; el estado IDLE/MOVING ya garantiza que el jugador puede rodar.

3. **[2026-05-21] `gain_experience()` debe usar `while`, no `if`, para múltiples subidas de nivel**
   Do instead: `while experience >= experience_to_next: _level_up()` en `CharacterStats.gain_experience()`.

---

## Shell y Confiabilidad de Comandos

1. **[2026-05-21] Las rutas Windows del workspace se mapean a `/sessions/exciting-dazzling-curie/mnt/rpg_godot/` en bash**
   Do instead: traducir `C:\Users\Aux comercial\Downloads\rpg_godot_base\rpg_godot\` → `/sessions/exciting-dazzling-curie/mnt/rpg_godot/` antes de cualquier comando shell.

---

## Directivas del Usuario

1. **[2026-05-21] El usuario prefiere trabajo silencioso: corregir y entregar sin explicaciones verbosas**
   Do instead: hacer las correcciones directamente. No narrar cada cambio en el chat a menos que el usuario lo pida explícitamente.
