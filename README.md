# Protect City

Jogo de **Tower Defense** em Pixel Art desenvolvido na **Godot Engine 4.6**, seguindo uma arquitetura modular baseada em composição de componentes, recursos (`Resource`) e comunicação desacoplada por eventos (`Event Bus`).

## Visão Geral

- **Engine:** Godot 4.6 (Mobile Renderer / Jolt Physics)
- **Linguagem:** GDScript
- **Resolução Base:** `480x270` (janela `1280x720`, modo `canvas_item`)
- **Cena Inicial:** `res://src/main.tscn`

## Mecânicas Principais

- **Economia e Loja:** Coleta de moedas/sóis gerados periodicamente no mapa (`CurrencySpawnerComponent`) ou por torres geradoras (`GeneratorTower`). A barra de loja (`ShopBar` / `ShopSlot`) exibe o custo de cada torre e escurece os pacotes quando não há saldo suficiente.
- **Posicionamento em Grid:** Compra e posicionamento de torres nas células válidas do tabuleiro (`GridComponent` / `GridManager`) com pré-visualização (`GhostTower`).
- **Torres:**
  - `GeneratorTower`: gera moedas periodicamente em sua área.
  - `ShooterTower`: detecta inimigos na mesma faixa (`LaneDetectorComponent`) e dispara projéteis (`ProjectileLauncherComponent`).
  - `BlockTower`: torre defensiva de alta resistência para conter o avanço inimigo.
- **Ondas e Inimigos:** Sistema de ondas configurável por recursos (`WaveManager`, `WaveTracker`, `LaneSpawner`, `WaveBudgetGenerator`).

## Arquitetura e Estrutura de Diretórios

```text
protect-city/
├── assets/
│   ├── fonts/         # Fontes pixel art (PressStart2P, PublicPixel, upheavtt)
│   ├── levels/        # Sprites e previews de mapas/moedas
│   ├── sounds/        # Música de background e efeitos sonoros (SFX)
│   └── sprites/       # Spritesheets de torres, inimigos, projéteis e sementes
└── src/
    ├── main.tscn      # Tela inicial do jogo
    ├── main.gd
    ├── singletons/    # Autoloads globais
    │   ├── game_events.gd   # Barramento global de eventos (Event Bus)
    │   ├── game_layers.gd   # Camadas de CanvasLayer e Physics Layers
    │   ├── game_debug.gd    # Logs configuráveis de debug
    │   └── audio_manager.gd # Música de fundo e SFX
    ├── components/    # Componentes reutilizáveis (combat, movement, towers)
    ├── towers/        # Definições (.gd), recursos (.tres) e cenas de torres
    ├── enemies/       # Definições (.gd), recursos (.tres) e cenas de inimigos
    ├── levels/        # Níveis, grid, economia, spawner de moedas e ondas
    └── ui/            # Elementos e cenas da interface do usuário UI
```

### Autoloads (`project.godot`)

| Singleton | Responsabilidade |
| :--- | :--- |
| `GameEvents` | Barramento global de sinais para desacoplar UI, economia, grid, combate e ondas. |
| `GameLayers` | Gerencia as camadas de renderização (`Game`, `UI`, `Overlay`) e bitmasks de colisão. |
| `GameDebug` | Centraliza logs de torres, economia, ondas e nível. |
| `AudioManager` | Gerencia a trilha sonora e efeitos sonoros. |

### Componentes

Componentes reutilizáveis localizados em `src/components/`, combinados via composição nas cenas de torres, inimigos e projéteis:

| Componente | Responsabilidade |
| :--- | :--- |
| `HealthComponent` | Gerencia vida máxima/atual, dano, cura e estado de morte. |
| `HurtboxComponent` | Área passiva (`Area2D`) configurada por facção (`TOWER` ou `ENEMY`) que repassa o dano recebido para o `HealthComponent`. |
| `HitboxComponent` | Área ativa (`Area2D`) que aplica dano ao colidir com uma `HurtboxComponent` compatível e emite `hit_applied`. |
| `CooldownComponent` | Encapsula um `Timer` para controlar o tempo de recarga entre ações e emite `cooldown_finished`. |
| `LaneDetectorComponent` | Utiliza nós `RayCast2D` por facção para detectar alvos na faixa e emitir `target_detected` e `target_lost`. |
| `ProjectileLauncherComponent` | Instancia a cena do projétil no `spawn_point` (`Marker2D`), adiciona na camada de projéteis e emite evento `projectile_launched`. |
| `LinearMovementComponent` | Move o `target_node` em linha reta com velocidade e direção configuráveis. |
