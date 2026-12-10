# Checklist de arte do Night Raven

Cada etapa passa pela aprovação do autor. Marque como concluída somente após uma aprovação explícita. Se precisar de ajustes, registre o feedback e mantenha a etapa aberta. Se o autor pedir para deixar para depois, marque como **Adiado · a fazer**.

## 1. Unificar o visual do protagonista

- [x] **Referência escolhida** · Usar o visual do quarto quadro da comparação, da varrida lateral 2.5D, para orientar silhueta, proporções, cabelo, regata, calça, bainha e expressão.
- [x] **Aprovado** · [Varrida refinada](sprites/personagem/varrida-lateral-com-giro-2p5d-v5.pxo) com 16 quadros na tag `atk_sweep`, incluindo a subida da lâmina reta em quatro poses intermediárias. A folha PNG acompanha o [JSON de duração](sprites/personagem/varrida-lateral-com-giro-2p5d-v5.json).
- [x] **Modelo de continuidade · aprovado** · A [amostra com seis poses](sprites/personagem/amostra-continuidade-combo-v4.png) usa o combo v4 como referência para rosto, volume do rabo de cavalo, ombros, botas, roupa e bainha.
- [ ] **Aplicação do modelo · em revisão** · Os 44 quadros de corrida, pulo e parede já usam a referência aprovada do combo v4. As novas folhas preservam as células de 192 × 160 px, a ordem, as tags e as durações das versões anteriores. O fim da frenagem, o início do pulo e o fim da aterrissagem usam o mesmo quadro neutro.
  - Corrida e frenagem v2, 16 quadros. [Pixelorama](sprites/personagem/corrida-e-frenagem-com-bainha-v2.pxo) · [PNG](sprites/personagem/corrida-e-frenagem-com-bainha-v2.png) · [JSON](sprites/personagem/corrida-e-frenagem-com-bainha-v2.json).
  - Pulo e aterrissagem v2, 15 quadros. [Pixelorama](sprites/personagem/pulo-direita-com-bainha-v2.pxo) · [PNG](sprites/personagem/pulo-direita-com-bainha-v2.png) · [JSON](sprites/personagem/pulo-direita-com-bainha-v2.json).
  - Apoio, deslizamento e rebote v3, 13 quadros. [Pixelorama](sprites/personagem/rebote-parede-com-bainha-v3.pxo) · [PNG](sprites/personagem/rebote-parede-com-bainha-v3.png) · [JSON](sprites/personagem/rebote-parede-com-bainha-v3.json).
- **Estudo descartado** · O manequim modular saiu da lista ativa após a avaliação visual da montagem. As próximas artes do protagonista partem do visual da varrida v5 e do combo v4 aprovados.
- O recurso de arte do jogo já aponta para o combo v4 e para as folhas recentes de corrida, pulo e rebote, todas com quadros de 192 × 160 px. A esquiva ainda aponta para a folha antiga de 96 × 112 px, com a espada na mão.

## 2. Combo de três golpes — concluído

- [x] **Concluído · v4 aprovada** · A versão de referência está salva em [Pixelorama](sprites/personagem/combo-tres-cortes-2p5d-v4.pxo), [folha PNG](sprites/personagem/combo-tres-cortes-2p5d-v4.png) e [JSON de duração](sprites/personagem/combo-tres-cortes-2p5d-v4.json).
- A varrida abre a sequência (`atk_1`, quadros 1–15). O corte diagonal com duas mãos vem em seguida (`atk_2`, quadros 16–29). O personagem recolhe a espada, solta a mão livre e chega à guarda neutra (`guard_neutral`, quadro 30) antes da estocada de uma mão (`atk_3`, quadros 31–42). A prévia sustenta a guarda por 0,21 s.
- O histórico da [v2](sprites/personagem/combo-tres-cortes-2p5d-v2.pxo) registrava a falta de poses intermediárias nos quadros 19–21, o desalinhamento da lâmina e do cabo no quadro 22 e a necessidade de revisar a sobreposição entre cabelo e espada. A v4 usa a sequência e a numeração acima.
- A aprovação registrada é da prévia de arte. O teste em jogo fica para a integração.

## 3. Refazer repouso, caminhada e corrida

- [x] **Repouso · aprovado** · A [folha de oito quadros](sprites/personagem/repouso-direita-com-bainha-v1.png) no visual do combo v4, com espada embainhada, semblante sério e respiração sutil, foi aprovada como referência de escala para a locomoção. A pose e o ritmo estão no [projeto Pixelorama](sprites/personagem/repouso-direita-com-bainha-v1.pxo), na tag `idle`.
- [x] **Caminhada · aprovada** · A [folha de oito quadros](sprites/personagem/caminhada-direita-com-bainha-v1.png) com espada embainhada, braços em oposição à passada e rotação dos ombros foi aprovada. O ciclo dura 1 s e usa a tag `walk` no [projeto Pixelorama](sprites/personagem/caminhada-direita-com-bainha-v1.pxo).
- [x] **Corrida e frenagem · aprovadas** · A corrida alterna braços e ombros a cada passada, com a espada embainhada. A frenagem começa no apoio da corrida, encurta a passada e recupera a pose exata do repouso aprovado. São oito quadros em `run` e oito em `run_stop`, disponíveis no [projeto Pixelorama](sprites/personagem/corrida-e-frenagem-com-bainha-v1.pxo), na [folha PNG](sprites/personagem/corrida-e-frenagem-com-bainha-v1.png) e no [JSON de duração](sprites/personagem/corrida-e-frenagem-com-bainha-v1.json).
- [x] **Esquiva com bainha · aprovada** · Oito quadros de 192 × 160 px, com a espada embainhada durante o avanço baixo e a recuperação. [Projeto Pixelorama](sprites/personagem/esquiva-direita-com-bainha-v2.pxo) · [Folha PNG](sprites/personagem/esquiva-direita-com-bainha-v2.png) · [JSON de duração](sprites/personagem/esquiva-direita-com-bainha-v2.json).
- Aprovação: prévia de cada ciclo e comparação com o combate na mesma escala de exibição.

## 4. Revisar pulo e rebote na parede

- [x] **Pulo e aterrissagem · aprovados** · No visual do combo v4, com a espada embainhada. Na queda, o pé da frente busca o chão e toca primeiro. O segundo apoio e a flexão dos joelhos absorvem o impacto, seguidos da recuperação até a pose aprovada de repouso. São 15 quadros nas tags `jump_start`, `jump_up`, `jump_fall` e `land`. [Projeto Pixelorama](sprites/personagem/pulo-direita-com-bainha-v1.pxo) · [Folha PNG](sprites/personagem/pulo-direita-com-bainha-v1.png) · [JSON de duração](sprites/personagem/pulo-direita-com-bainha-v1.json).
- [x] **Deslizamento e rebote na parede · aprovados** · O personagem apoia a palma e uma bota na parede e mantém o joelho flexionado enquanto desliza. Na saída, o olhar e o tronco começam a virar enquanto a mão ainda toca a parede. A perna de apoio estende para impulsionar o salto na direção oposta. A espada fica embainhada ao longo dos 13 quadros, organizados nas tags `wall_attach`, `wall_slide`, `wall_push` e `wall_jump`. [Projeto Pixelorama](sprites/personagem/rebote-parede-com-bainha-v2.pxo) · [Folha PNG](sprites/personagem/rebote-parede-com-bainha-v2.png) · [JSON de duração](sprites/personagem/rebote-parede-com-bainha-v2.json).
- Aprovação depois de revisar a sequência animada de cada transição.

## 5. Criar o campo de treinamento com profundidade

- [x] **Campo de treinamento industrial · aprovado** · [Arte 2D do cenário](concepts/campo-treinamento-industrial-2p5d-v1.png), com faixa livre para movimentação e golpes, alvos de madeira e lona no plano intermediário e passarelas recuadas na névoa azul. A escala e a profundidade foram apresentadas com o sprite de repouso ampliado em 2× sobre a faixa central.
- [x] **Obstáculos de treino · aprovados** · Posicionar as peças avulsas na hora de montar o cenário. Os três objetos estão em PNGs transparentes independentes. [Cavalete baixo](sprites/cenario/obstaculos-treino-v1/cavalete-baixo.png) · [Caixote reforçado](sprites/cenario/obstaculos-treino-v1/caixote-reforcado.png) · [Plataforma metálica](sprites/cenario/obstaculos-treino-v1/plataforma-metalica.png).
- [ ] **Poço de escalada · em revisão** · [Segunda área de treino em 2D](concepts/campo-treinamento-escalada-2p5d-v1.png), com piso inferior, duas faces de apoio e um patamar alto à esquerda. A prévia usa o pulo e o rebote para mostrar três impulsos alternados até a chegada. A escala da rota pertence à prévia de arte.

## 6. Criar o sprite de um inimigo com padrão

- [ ] **A fazer** · Apresentar uma silhueta de inimigo compatível com o campo de treinamento e com o estilo aprovado do protagonista.
- [ ] **A fazer** · Animar um ciclo de combate com antecipação visível, ataque e recuperação, com tempo para o jogador reconhecer o padrão.
- Aprovação: avaliar o visual e o padrão em uma prévia animada antes de fechar a etapa.

## Organização dos próximos sprites no Pixelorama

- Manter camadas editáveis para corpo, cabelo, dobras, bainha, arma e efeitos visualmente separados. Na prévia de combate, conferir também se a pose e a trajetória da arma são legíveis com o rastro oculto.
- Marcar os estados na linha do tempo conforme forem produzidos. Usar `idle`, `walk`, `run`, `jump_up`, `jump_fall`, `land`, `atk_1`, `atk_2`, `atk_3`, `grapple`, `hurt`, `knockdown` e `get_up` como referência de nomenclatura. As tags organizam o material de arte.
- Entregar o `.pxo` editável e a folha PNG com JSON de exportação. Conferir a ordem dos quadros, os limites de cada célula e as durações em relação à linha do tempo do `.pxo`.
- Nos estudos 2.5D, usar profundidade visual no cenário e manter consistente a linha de apoio dos pés e da sombra. A hierarquia de nós, as hitboxes e o hitstop ficam como referência para uma futura etapa de integração na Godot.

### Estimativa de produção

Usar a tabela de referência para planejar o conjunto. Os totais são aproximados e incluem ações de escopo futuro.

| Categoria | Exemplos | Quadros por ação | Total aproximado |
| --- | --- | --- | --- |
| Locomoção | Repouso, caminhada, corrida, salto e aterrissagem | 4 a 8 | 35 |
| Combos e agarrão | Combo de três golpes, ataque de corrida, ataque aéreo, agarrão e arremesso | 5 a 8 | 45 |
| Especiais | Esquiva e golpes especiais | 6 a 10 | 25 |
| Dano e queda | Reação ao dano, recuo no ar, caída e levantar | 2 a 6 | 20 |
| Contexto | Pegar item, usar arma, entrada e vitória | 3 a 6 | 20 |
| **Total** | | | **145** |
