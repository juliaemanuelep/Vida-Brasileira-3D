# Vida Brasileira 3D

Simulador de vida em terceira pessoa para Android, desenvolvido em Godot 4.

## Conceito

- Cidade brasileira fictícia.
- Personagem controlado por joystick virtual e câmera por toque.
- Progressão começando sem dinheiro e sem moradia.
- Dinheiro, fome, energia, trabalho, alimentação e moradia.

## Protótipo implementado

- Bairro 3D com ruas, calçadas, casas, praça e iluminação.
- Personagem em terceira pessoa com controles de toque.
- HUD de dinheiro, fome e energia.
- Trabalho no quiosque: R$ 60 por turno.
- Trabalho de entregas: R$ 90 por serviço.
- Barraca de comida: refeição por R$ 15.
- Banco da praça para recuperar energia.
- Casa própria por R$ 1.500, com interior simples e opção de entrar/sair.
- Pousada com aluguel de quarto por R$ 100 para recuperar energia.
- Carro próprio dirigível com controles de toque, direção, ré, câmera e indicador de velocidade.
- Três veículos de trânsito circulando pela avenida.
- Semáforo com ciclo de verde, amarelo e vermelho, coordenando os dois sentidos da via.
- Cinco moradores humanoides com rotas e animação procedural de caminhada.
- Árvores e postes de iluminação distribuídos pelas calçadas.
- Limites físicos do mapa e retorno a uma posição segura em caso de queda.
- Salvamento também ao pausar ou perder o foco do aplicativo.
- Salvamento automático de dinheiro, fome, energia, posição e propriedade da casa a cada 10 segundos e ao fechar o jogo.

## Próximas etapas

1. Evoluir os modelos 3D, animações e rotinas dos moradores.
2. Expandir o trânsito com cruzamentos, semáforos e regras de circulação.
3. Expandir o salvamento para veículos, inventário e outras evoluções.
4. Melhorar os modelos 3D e os interiores.
5. Testar e preparar exportação para Android.

## Requisitos

Godot 4.x com renderizador Compatibility. A exportação para Android exige templates de exportação e configuração do SDK Android.
