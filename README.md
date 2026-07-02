# RPG Godot 4 — Base del Proyecto
> Top-down 2D · Combate en tiempo real · Godot 4.x

---

## 📁 Estructura de Carpetas

```
res://
├── actors/
│   ├── BaseActor.gd          ← Clase base: salud, maná, daño
│   ├── player/
│   │   ├── Player.gd         ← Controlador principal del jugador
│   │   └── PlayerStateMachine.gd
│   ├── enemies/
│   │   └── BaseEnemy.gd      ← IA base: idle → chase → attack
│   └── npc/
├── combat/
│   ├── hitboxes/
│   │   └── HitboxManager.gd  ← Hitboxes de ataque por dirección
│   ├── abilities/            ← Futuras habilidades especiales
│   └── effects/              ← Efectos visuales de combate
├── ui/
│   ├── hud/                  ← Barra de vida, maná, stamina
│   ├── menus/                ← Menú principal, pausa, game over
│   └── dialogs/              ← Cuadros de diálogo / NPC
├── world/
│   ├── maps/                 ← Escenas de los mapas
│   ├── objects/              ← Cofres, puertas, trampas
│   └── interactables/        ← Objetos con los que el jugador interactúa
├── systems/
│   ├── inventory/            ← Sistema de inventario
│   ├── quests/               ← Sistema de misiones
│   ├── dialogue/             ← Motor de diálogos
│   └── save/                 ← Guardado y carga
├── resources/
│   ├── stats/
│   │   └── CharacterStats.gd ← Resource de estadísticas
│   ├── items/                ← Resources de ítems
│   └── enemies/              ← Resources de configuración de enemigos
├── autoloads/
│   └── GameManager.gd        ← Singleton global
└── utils/
    └── InputMap.md           ← Referencia de controles
```

---

## 🚀 Cómo importar en Godot 4

1. Copia toda esta carpeta dentro de `res://` de tu proyecto Godot.
2. Registra el Autoload:
   - **Project → Project Settings → Autoload**
   - Agrega `res://autoloads/GameManager.gd` con nombre `GameManager`
3. Configura el Input Map (**Project Settings → Input Map**) según `utils/InputMap.md`.

---

## 🎮 Árbol de nodos del jugador

```
Player  [CharacterBody2D]  ← Player.gd
├── CollisionShape2D
├── AnimationPlayer
├── HitboxManager  [Node2D]  ← HitboxManager.gd
│   ├── HitboxUp    [Area2D] + CollisionShape2D
│   ├── HitboxDown  [Area2D] + CollisionShape2D
│   ├── HitboxLeft  [Area2D] + CollisionShape2D
│   └── HitboxRight [Area2D] + CollisionShape2D
├── HurtBox  [Area2D] + CollisionShape2D
└── InteractionArea  [Area2D] + CollisionShape2D
```

---

## ⚔️ Flujo de combate

```
Jugador presiona "attack"
       │
       ▼
PlayerStateMachine → ATTACKING
       │
       ▼
HitboxManager.activate_hitbox(facing_direction, damage)
       │
       ▼
Area2D detecta colisión con enemigo
       │
       ▼
BaseEnemy.take_damage(damage - defense)
       │
       ▼
health_changed signal → HUD actualiza barra
```

---

## 📋 Próximos pasos sugeridos

- [ ] Crear el `.tscn` del Player en el editor
- [ ] Asignar un `CharacterStats.tres` (recurso) al jugador
- [ ] Implementar `HUD.gd` (barra de vida conectada a `health_changed`)
- [ ] Crear primer enemigo heredando `BaseEnemy`
- [ ] Sistema de inventario en `systems/inventory/`
- [ ] Sistema de guardado en `systems/save/`
