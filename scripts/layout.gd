extends RefCounted
## Coordenadas compartilhadas entre city.gd e player.gd (fonte única).

const WORLD_HALF_SIZE := 50.0
const KILL_Y := -20.0
const PLAYER_SPAWN := Vector3(0.0, 1.2, 12.0)
const INTERIOR_ORIGIN := Vector3(1000.0, 0.0, 1000.0)

# Pontos de interação (onde o jogador fica em frente ao local).
const WORK_POS := Vector3(7.8, 0.0, -8.0)
const DELIVERY_POS := Vector3(-7.8, 0.0, -8.0)
const FOOD_POS := Vector3(6.2, 0.0, 12.0)
const REST_POS := Vector3(0.0, 0.0, -43.0)
const HOME_POS := Vector3(-15.5, 0.0, -30.0)
const RENTAL_POS := Vector3(15.5, 0.0, -24.5)

# Pousada ocupa o lote da casa da direita em z = -30.
const RENTAL_BUILDING_Z := -30.0
