# NIGHT RAVEN — Aprendizados de arte 2D

Este registro acompanha a [direção artística](ART_DIRECTION.md), orienta a [inspeção de qualidade](ART_QUALITY_CHECKLIST.md) e referencia o estado das tarefas na [checklist de produção](../art/CHECKLIST.md). Atualize a entrada correspondente sempre que um problema relevante for identificado ou corrigido. Um teste localizado só valida o trecho observado. Para promover uma solução a padrão aprovado, registre a versão, os quadros inspecionados, a comparação visual e o resultado da reprodução quando a peça for animada.

## Estudo 01 — Caimento da regata e leitura das camadas

| Modelo | Material inspecionado | O que se vê |
| --- | --- | --- |
| A · Codex | WebP estático de 257 × 379 px, personagem em repouso | A regata cinza tem um contorno irregular junto ao ombro e uma cava pouco definida. Os contrastes se espalham pelo peito e pelas costelas, com leitura descontínua da alça e da costura lateral. A transição entre a barra e o cós fica pouco marcada. Calça e botas têm valores próximos, com pouca separação na junção. |
| B · Gemini | WebP estático de 864 × 1152 px, personagem em repouso | As alças passam sobre os ombros, a borda da cava contorna o deltoide e a axila recebe uma sombra localizada. No tronco, os valores ajudam a ler o peitoral, o abdômen e a lateral. A barra branca termina junto ao cós escuro. As dobras da calça se concentram na virilha e nos joelhos, e a bota tem leitura própria na boca e no solado. |

[Modelo A — Codex](../art/referencias/estudo-01-caimento/modelo-a-codex.webp) · [Modelo B — Gemini](../art/referencias/estudo-01-caimento/modelo-b-gemini.webp)

Os dois arquivos mostram poses estáticas e foram fornecidos com dimensões de imagem distintas. A comparação sustenta princípios de caimento, luz e separação de materiais. O movimento, a resolução real dos cels, a anatomia sob a roupa e a separação entre camadas precisam ser verificados no projeto. O modelo B orienta a leitura do vestuário. A anatomia, as proporções, a escala, as botas e a pose vêm das referências aprovadas do NIGHT RAVEN.

### Evidências no material do projeto

- **Ombro e cava.** Nos quadros 12 e 16 do combo modular, o braço sobe e a abertura da regata fica visualmente abaixo do ombro. No quadro 23, a comparação com a base isolada expôs a sobreposição do tecido sobre o deltoide e uma faixa de pele nas costas onde a peça deveria continuar. A origem confirmada nesses quadros está no desenho e na oclusão da camada da regata. Alterar todo o corpo ou transladar a peça manteria o erro local de contorno.
- **Cintura e antebraço.** As revisões da v5 localizaram desencontros entre barra e cós em poses inclinadas e uma faixa de pixels da regata atravessando o antebraço no quadro 23. A faixa pôde ser isolada na camada `upper_clothing`. Considere também revisar `lower_clothing` onde o cós forma um degrau, mas valide a origem de cada faixa alternando as camadas.
- **Tons e materiais.** O modelo A mostra menos separação de valores na junção da bota com a calça e contraste difuso na regata. O modelo B demonstra como uma sombra de contato localizada e uma borda contínua podem separar tecido, pele e couro. A iluminação irregular entre poses é um risco distinto e exige comparar as folhas ou a reprodução do mesmo sprite.
- **Montagem e anatomia.** A silhueta oficial é o controle para testar se um formato estranho vem da pose ou da roupa. As duas imagens, por si sós, não identificam qual método produziu o defeito, nem confirmam inconsistência da anatomia-base. Uma hipótese a investigar em outros casos é o uso de uma máscara da peça sem referências suficientes de clavícula, peitoral, costelas e cintura.

### Soluções testadas e pendências

| Solução | Validação disponível | Próxima verificação |
| --- | --- | --- |
| Isolar a base e sobrepor a regata quadro a quadro para encontrar a interseção | Aplicado no diagnóstico do combo. A inspeção comparativa localizou a faixa sobre o braço e o trecho descoberto das costas. | Repetir para cada pose nova, incluindo costas e cintura. |
| Ajustar poucos pixels da alça e da barra | Testado na v5 inicial. O feedback confirmou que o efeito de roupa flutuando persistiu. | Quando o contorno estiver incorreto, redesenhar a cava e o painel de tecido. |
| Recortar o tecido atrás do braço, prolongar o painel sobre as costas, fechar o contorno junto ao pescoço | A segunda amostra do quadro 23 foi considerada melhor pelo autor. O autor acrescentou cor junto ao pescoço e solicitou detalhamento. O teste comprova a melhora local daquela pose. [Amostra editável](../art/sprites/personagem/combo-modular-cortes-v5/combo-modular-v5-q23-costas-cava.pxo) | Redesenhar e revisar as demais poses no Pixelorama. Confirmar a continuidade do caimento e da cor durante o combo inteiro. |
| Fechar a gola nas demais poses, ajustar sombras e dobras e limpar o tecido atrás dos braços | A [regata v6](../art/sprites/personagem/combo-modular-cortes-v5/combo-modular-v6-regata.pxo) foi ajustada diretamente no Pixelorama. Os 33 quadros foram inspecionados e o combo foi reproduzido com cabelo e espada visíveis. A revisão do quadro 1 motivou a substituição deste corte. | Conferir a continuidade do acabamento com a prévia do combo antes dos efeitos. |
| Conferir separadamente o tecido visível em cada lado do braço | Na [v9](../art/sprites/personagem/combo-modular-cortes-v5/combo-modular-v9-regata.pxo), o antebraço divide a regata em áreas independentes. Na primeira passagem faltaram a lateral do quadro 10, parte do peito no 24 e a barra no 31. Os trechos foram refeitos e conferidos no arquivo salvo e na folha exportada. | Inspecione cada área entre braço, ombro e cós. Alterne entre a peça isolada e a composição. Confira a continuidade da barra sob o antebraço e compare os retornos 27, 30 e 33 com o repouso aprovado. |
| Conferir a borda externa das costas sob o cabelo | Na v9, o autor identificou pele descoberta nos quadros 17 a 19. No 19, faltavam até seis pixels de tecido numa linha do alto das costas. A [v10](../art/sprites/personagem/combo-modular-cortes-v5/combo-modular-v10-regata.pxo) cobre as lacunas identificadas nos quadros 16 a 23 sem ultrapassar a base. A v11 aprovada preserva essa correção. | Alterne a regata e o cabelo. Compare linha por linha o limite do tecido com o da pele entre a nuca e o cós. Examine tanto a pose compartilhada quanto a continuação da flexão. Reconfira em movimento. |
| Revisar a alça quando o braço volta a baixar | No quadro 25 da v10, a alça terminava antes de alcançar as costas sob o cabelo. Na [v11](../art/sprites/personagem/combo-modular-cortes-v5/combo-modular-v11-regata-q25.pxo), o tecido contorna o ombro até a lateral da cava. **Validada em sequência** nos quadros 24–26. O autor aprovou a regata v11 nos 33 quadros do combo. | Compare as poses com e sem cabelo. Siga a alça da nuca até a curva do ombro e preserve a separação entre braço e tronco. |
| Comparar a mesma pose entre tags para localizar saltos na roupa | Os quadros 8 e 9 tinham a mesma pose corporal, mas o desenho da regata mudava na troca de ataque. Na v6, a regata é idêntica nos dois quadros. A v12 corrigiu a sobreposição do cós no quadro 9. | Compare a base e cada peça isoladamente nas passagens de estado. Sempre confira a composição após igualar uma camada. |
| Redesenhar a regata do repouso com a base corporal visível | Na v6, a borda da regata lembrava uma manga curta. Na [v7](../art/sprites/personagem/combo-modular-cortes-v5/combo-modular-v7-regata-q01.pxo), a alça ainda começava abaixo do alto do ombro e o contorno roxo fazia a peça parecer colada. O autor reprovou a amostra e enviou uma referência de caimento. Na [v8](../art/sprites/personagem/combo-modular-cortes-v5/combo-modular-v8-regata-q01.pxo), a alça foi levada até o alto do ombro, a cava recuou sob o deltoide e as sombras se concentraram na lateral, sob o peitoral e no cós. O autor aprovou o encaixe da v8 no quadro 1. | Confira o percurso da alça em relação à base do pescoço, a passagem da cava por trás do braço e a continuidade do plano lateral. Compare a composição com a referência antes de aprovar uma peça só porque seus pixels estão dentro da silhueta. |
| Transferir para calça e botas a separação de volumes e materiais observada no modelo B | Princípio observado na referência. A aplicação sistemática aos sprites do projeto segue por validar. | Comparar quadril, dobra do joelho, boca da bota e apoio do pé em poses abertas, flexionadas e em movimento. |

### Prevenção

1. Abra a pose vinculada ao `body_base` e confira a posição dos ombros, do peitoral, das costelas, da cintura e do quadril antes de desenhar.
2. Desenhe a peça no Pixelorama seguindo esses pontos, os planos perto e longe e a rotação do tronco. Faça a alça pousar no ombro e determine em que lado da cava cada braço passa.
3. Alterne camadas e compare contra a silhueta. Confirme que as costas estão cobertas onde o desenho prevê, que o tecido não invade o deltoide ou o antebraço e que a barra encontra o cós.
4. Revise o movimento. Preste atenção a cintilação, faixas de pele que aparecem em um único quadro e mudanças súbitas de alça, textura e volume ao passar para outra pose.

## Calça do combo modular · revisão sem espada

**Calça v12 validada em sequência e aprovada pelo autor sem espada.** Na [v11](../art/sprites/personagem/combo-modular-cortes-v5/combo-modular-v11-regata-q25.pxo), o cós cortava o antebraço nos quadros 9 e 22. No 24, o tecido separava visualmente o punho do braço. Ao ocultar a arma e os dedos do cabo, também ficaram visíveis trechos de coxa descobertos entre a regata e a calça nos quadros 20–23.

Na [v12](../art/sprites/personagem/combo-modular-cortes-v5/combo-modular-v12-calca.pxo), o recorte de `lower_clothing` acompanha o antebraço em primeiro plano. A borda superior da coxa acompanha a inclinação da perna sob a barra. Conferir sempre o tecido dos dois lados do braço e comparar a mesma pose nas transições 8/9, 16/17 e 1/27/30/33. A sequência e as recuperações foram revistas sem mudar o corpo ou a regata.

**Diagnóstico na v12.** No 29, a calça era opaca sob os 30 pixels de `arms_in_front` que representavam os dedos do cabo. No 25, os 28 pixels dessa camada também ficavam sobre a calça. Ocultar apenas `weapon` deixa esses dedos visíveis. Para avaliar a roupa, desligar as duas camadas juntas. No 29 havia ainda uma linha vertical escura no próprio tecido, suavizada na v12.

**Encaixe da espada na [v13](../art/sprites/personagem/combo-modular-cortes-v5/combo-modular-v13-espada.pxo) · validado em sequência e reconhecido como resolvido pelo autor.** A espada e os dedos estavam alinhados entre si, mas afastados da mão nos quadros 25 e 29. Também havia pequenos desencontros nos quadros 2, 24 e 28. As duas camadas receberam o mesmo deslocamento em cada pose no Pixelorama. No 25, o sombreamento antigo criava uma faixa escura no dorso da mão. Dez pixels dos dedos receberam um tom da pele da própria pose.

Para prevenir a repetição, conferir primeiro a mão sem o equipamento, depois ativar a espada e por último os dedos. Inspecionar os retornos individuais e o combo. A lâmina pode passar à frente da roupa em perspectiva. Nesta sequência, todos os 895 pixels de `arms_in_front` coincidem com a pele visível sob o equipamento e com a camada `weapon`. A comparação dos quadros também confirmou a preservação das roupas e da anatomia.

## Outros problemas já registrados

| Observação | Evidência e correção registrada | Prevenção |
| --- | --- | --- |
| Identidade e volume mudavam entre ataques, corrida, pulo, parede e esquiva | O teste em jogo levou à unificação pelo modelo do combo v4. O visual atualizado de 44 quadros foi aprovado. A entrada da corrida v3 é uma revisão adicional ainda aberta na checklist. | Compare repouso, locomoção e combate lado a lado, na mesma escala. Use ombros, braços, rabo de cavalo e botas como pontos de referência. |
| Salto de luminosidade entre poses | A diferença já era visível nas folhas de arte. Foram aproximados tons de pele e destaques da regata na corrida e na frenagem v3. O resultado segue em avaliação. | Compare paleta, material e direção de luz antes de atribuir o salto à integração. Valide também a troca entre estados. |
| A espada torcia ou saltava entre poses e a ação parecia estocada em cortes | No combo anterior, o histórico registra transição incompleta entre quadros 19–21, lâmina e cabo desalinhados no 22 e conflito de sobreposição com o cabelo. A varrida refinada acrescentou poses intermediárias com lâmina reta. A espada do combo modular também foi aprovada em camada própria. | Confira a trajetória sem rastro, do cabo à ponta. Mantenha pegada e apoio coerentes. Use `arms_in_front` para dedos sobre o cabo e confira a sobreposição do cabelo. |
| Golpes desconectados ou com pouco peso | Foram definidos passos, transferência de peso e poses de saída que preparam o próximo corte. O corpo-base do combo modular foi aprovado com transições compartilhadas e recuperações próprias para ações isoladas. | Procure poses intermediárias entre mudança de direção, execução e desaceleração. Compare os pés, quadril, mãos e trajetória antes de aprovar o encadeamento. |
| Mudança brusca ao parar, aterrissar ou sair da parede | Frenagem, aterrissagem e rebote ganharam poses intermediárias e tiveram prévias aprovadas. No teste, o bloco baixo acionou brevemente a pose de parede. A correção deste comportamento depende da integração. | Teste as emendas com a pose neutra, o primeiro contato no chão e a virada ainda no apoio de parede. Encaminhe ao responsável pelo código quando o defeito for a seleção do estado em jogo. |
| Continuidade da espada | Os ciclos anteriores usavam a espada embainhada. A direção atual mantém a espada na mão inclusive em repouso e na locomoção. | Verifique se há um único cabo visível e confira a bainha vazia isoladamente quando presente. |

Os estados oficiais, versões e aprovações continuam na [checklist de produção](../art/CHECKLIST.md).

## Primeiro corte do combo modular · v13 e v14

**Revisão v14 validada em sequência e aprovada pelo autor para o primeiro corte e sua recuperação.** Na v13, o encaixe dos dedos foi reconhecido como resolvido, mas o autor ainda percebeu o primeiro movimento como pouco fluido. Entre os quadros 3 e 4, o centro horizontal dos pixels de `arms_in_front` saltava de 44 para 96. O braço livre também trocava de lado de uma vez. A percepção de fluidez depende da sequência inteira.

Na [v14](../art/sprites/personagem/combo-modular-cortes-v5/combo-modular-v14-corte01.pxo), a passagem pelo quadro 4 divide esse deslocamento em 32 e 20 px. A adaptação da pose exigiu baixar o tronco e o cabelo em cinco pixels, conferir o cotovelo e redesenhar a sombra lateral da regata. A segunda passagem, no quadro 8, foi reposicionada para reduzir o avanço da bota. Na recuperação isolada, o quadro 30 interpola o retorno da mão. A duração total das duas tags foi preservada.

Compare antes e depois no mesmo ritmo e sem efeitos. Observe os dois braços, o topo da cabeça, o cós e a sola das botas. Ao transformar um quadro no Pixelorama, confira quais camadas estão bloqueadas e valide o resultado salvo. Ao mover poses entre tags, confira os limites das duas faixas. Nesta revisão, a tag `Idle_Return` chegou a incluir o primeiro quadro de `Recovery_01` e foi corrigida para terminar no quadro 29.

## Continuidade entre repouso e ataques · v15

**Continuidade conferida em sequência. O autor pediu revisão da mão e do primeiro corte.** Na v14, a espada sumia nos repousos 1, 29, 33 e 36. Faltavam os desenhos da espada e dos dedos sobre o cabo nesses quadros. Conferir apenas os ataques deixava passar a falha.

Na [v15](../art/sprites/personagem/combo-modular-cortes-v5/combo-modular-v15-continuidade.pxo), os quadros 1, 30, 34 e 39 compartilham a mesma pose em todas as camadas. O quadro 2 faz a passagem para a preparação. Os quadros 37 e 38 reaproveitam as poses 32 e 33 para suavizar o segundo retorno. As durações totais das sete tags foram mantidas.

Para repetir a verificação, reproduza cada saída separadamente, seguida de nova entrada. Compare a composição com as camadas `weapon` e `arms_in_front` isoladas. A verificação cobre o combo. A respiração e a locomoção com espada em mão ainda precisam de revisão própria.

## Mão direita no primeiro corte · v16

**Revisada internamente. O autor pediu a troca dos dois primeiros golpes.** Na v15, os dedos estendidos no quadro 1 davam a impressão de que o personagem só pegava a espada ao começar a se mover. No 5, os dois punhos se confundiam. No 9, os dedos da esquerda ainda apareciam sobre o cabo e sumiam no 10.

Na [v16](../art/sprites/personagem/combo-modular-cortes-v5/combo-modular-v16-mao-direita.pxo), a mão direita fechada se mantém na entrada e nos retornos. No Pixelorama, a revisão da mão e do antebraço esquerdos em `body_base` e `body_details` ficou limitada aos quadros 5 e 9 da cópia. O quadro 5 combina a palma aberta com a espada em perspectiva. No 9, foi preciso retirar também os pixels da pose antiga em `arms_in_front`. Mover só a mão de fundo deixava dedos soltos na imagem composta.

Confira o contorno dos dedos com e sem `weapon` e `arms_in_front`. Reproduza a entrada, a troca de perspectiva em 4–7 e a volta do braço livre em 8–10 em velocidade normal e lenta. Compare cada retorno com a pose de entrada em todas as camadas. A volta do braço ainda é rápida entre 8 e 9. A revisão manteve os tempos da v15.

## Continuidade dos dois primeiros arcos · v17

**Testada em amostra. O autor percebeu melhora e pediu refinamento da mão esquerda.** A revisão dos dedos na v16 resolveu a sobreposição local, mas a sequência ainda desagradou ao autor. Na [v17](../art/sprites/personagem/combo-modular-cortes-v5/combo-modular-v17-arcos.pxo), o estudo usa a mudança de altura das folhas de referência e a leitura dos arcos do esboço azul. A hipótese é que uma diagonal curta seguida de uma subida mais longa deixe os dois gestos mais fáceis de distinguir. Os desenhos vêm do próprio projeto. A inclinação da espada no quadro 17 diferencia a passagem da subida daquela do quadro 9.

**Verificação técnica em sequência.** Ao reorganizar poses no Pixelorama, a faixa de entrada passou a cobrir 1–9 e as cópias mantiveram as durações de origem. A faixa foi corrigida para 1–2 e os tempos de 3, 14 e 22 foram encurtados. Verificar limites e duração acumulada nas emendas, pois duas células de tags vizinhas podem conter a mesma pose. Na exportação, os pares 12/13 e 22/23 coincidem em todas as camadas.

Reproduzir a dupla com a saída curta e depois com o terceiro golpe. Observar se o movimento rápido da mão esquerda em 10–15 é legível e se a pose comum a 8 e 18 gera sensação de repetição. A continuidade dos pixels nas emendas foi verificada. A preferência pelo novo ritmo ainda depende do autor.

## Mão esquerda e produção direta · v18

**Testada em amostra. Avaliação do autor pendente.** Na folha de 16 poses do Gemini, a mudança de altura em 2–5, a rotação em 6–8 e a recuperação em 14–16 ajudam a ler o gesto. A lâmina ultrapassa a célula em 11, há um elemento escuro no quadril em 8–9 e a espada desaparece em 16. A folha reúne mais ações que os três golpes atuais e não informa as durações. Usar o gesto como referência e conservar as poses oficiais do projeto.

**Observado na v17.** O mesmo punho fechado se repete em 10 e 11. A mão permanece afastada em 12–13 e 14, depois aparece junto à outra em 15. A repetição da pose 12/13 é a emenda das duas tags. Para manter o ritmo, o [estudo v18](../art/sprites/personagem/combo-modular-cortes-v5/v18-mao-esquerda/comparacao.gif) redesenha punho e dedos em 10–14 nas camadas de anatomia e pele. A mão começa a abrir em 10 e se aproxima gradualmente até 14. O primeiro teste deixou dedos pontudos no 11. O contorno foi arredondado e um pixel da oclusão anterior foi removido de `arms_in_front` em 12 e 13.

**Resultado técnico.** A composição direta reproduziu os 42 quadros do PNG de controle da v17 pixel a pixel. A v18 alterou 12 cels em cinco quadros, sem deslocar as demais camadas. A sobreposição das 15 folhas de oito quadros reproduziu a amostra final. O arquivo PXO foi relido diretamente. A abertura no editor não foi testada. A passagem do corpo de 14 para 15 permanece rápida e não foi redesenhada.

**Prevenção.** Compare o braço isolado e composto na mesma escala e no mesmo tempo. Ao rever um contato, observe também o afastamento anterior e o primeiro quadro seguinte. Mantenha a concordância das silhuetas em `body_base` e `body_details`. Confira se sobraram dedos ou sombras em `arms_in_front`. Use o [fluxo direto](ART_DIRECTION.md#fluxo-de-arte-modular) apenas dentro do perfil verificado.

## Combo da referência de 16 poses · estudo 1

**Testado em amostra.** A passagem direta da preparação para a descida fazia as mãos saltarem de lado. Os quadros 7 e 13 da [sequência](../art/sprites/personagem/combo-16-poses-v1/camadas/sequencia.json) mostram, respectivamente, a passagem alta e o recolhimento do braço. No giro, a regata escondia uma faixa escura na cintura do manequim e um pixel isolado. A revisão ajustou a união do tronco com o quadril em `body_base` e `body_details`. Conferir essa conexão sem as roupas ao combinar desenhos novos com poses existentes.

A [montagem de sequência](../art/tools/montar_sequencia.py) reutiliza a leitura de cels e a exportação de prévias de `estudo_pxo.py`. Para reproduzir esta amostra, fornecer o PXO da v18, a pasta `camadas` do estudo com as folhas RGBA e `sequencia.json`, e um caminho de saída inédito sem extensão. A primeira pose deve coincidir com a do modelo. Os índices em `keyframes` começam em 1.

## Reprodução da folha do Gemini

**Testado com os 16 quadros fornecidos.** Para visualizar a própria folha em movimento, manter os desenhos e efeitos na ordem original. Uma divisão uniforme corta a espada do quadro 11 e transfere pixels ao quadro 12. Conferir também o topo do 3 e o rastro do 7. Usar margens específicas para cada pose e fixar o piso em uma tela comum. Os [tempos e pontos de alinhamento](../art/referencias/combo-gemini-16/tempos.json) pertencem à prévia. A fonte não indicava durações.

## Giro da referência do Gemini · v2

**Testado em amostra.** Na sequência original, o arco se fechava com pouca mudança de apoio entre os quadros 12 e 13. No [giro v2](../art/referencias/combo-gemini-16/giro-v2/giro.gif), oito novas poses mostram a troca de apoio, as costas, o perfil esquerdo e a frente. A pedido do autor, as vistas mais legíveis duram 130, 110 e 110 ms. O rastro foi dividido entre frente e fundo. Conferir as pontas dos arcos antes de exportar, pois na primeira passagem os dois arcos mais largos tocavam a borda esquerda. As folhas em `camadas` e a ordem de composição em `tempos.json` se referem só aos oito desenhos inseridos. Os 16 originais continuam achatados e preservados na folha completa.

## Avanço e giro na folha de 18 quadros

**Testado em amostra.** A grade tracejada da referência passa pelos rastros. Remover linhas inteiras interrompe o arco nos quadros 5, 11 e 14. Preservar as interseções com o desenho e revisar os trechos claros em ampliação. A folha de revisão usa 232 × 160 px para acomodar o alcance do quadro 9 e a margem esquerda do 13 sem reduzir o personagem. O [registro da prévia](../art/referencias/combo-avanco-giro-18/tempos.json) separa o alinhamento pelo piso do deslocamento horizontal opcional. Os 18 desenhos vieram da referência. A duração foi definida para a prévia.

## Avanço e giro · v2 com 45 quadros

**Testado em amostra.** Na folha de 18 poses, a troca de lado entre 12 e 13 acontece com o tronco ainda de costas. Na [versão com avanço](../art/referencias/combo-avanco-giro-18/v2/com-avanco.gif), as poses originais 12 e 13 estão nos quadros 28 e 32. Os três desenhos entre elas aproximam os pés e mostram a passagem por trás do tronco. Os quadros 33–37 mostram a nuca, o perfil, a abertura da passada e a volta à frente. Na revisão, o cabelo mudava de lado cedo demais. Ajustamos a direção e o comprimento visível da mecha durante a virada.

Conferir o apoio com o deslocamento horizontal aplicado e rever o [giro a meia velocidade](../art/referencias/combo-avanco-giro-18/v2/giro-lento.gif). Comparar os contornos e o sombreado dos braços com os desenhos vizinhos. Na folha, os 18 originais continuam planos. As dez folhas de camadas correspondem aos 27 intermediários, na ordem indicada em [tempos.json](../art/referencias/combo-avanco-giro-18/v2/tempos.json). A regata e o tronco estão juntos neste estudo da referência. A versão modular do protagonista continua separada.

## Avanço e giro · acabamento v3

**Testado em amostra.** Nos intermediários da v2, a faixa escura entre ombro e cotovelo separava o braço em blocos. A granulação da calça chegava à sombra no chão. Nos quadros 31 e 33, a sola ficava plana de ambos os lados do apoio inclinado do original 32. Comparar os grupos 25–28, 28–32 e 32–38 na [revisão lado a lado](../art/referencias/combo-avanco-giro-18/v3/comparacao-giro.gif).

Na v3, o sombreado segue o volume do braço até o punho. A sombra da cava fica na regata. Os rostos reaproveitam desenhos da fonte na escala nativa. As mechas, as dobras das costas, os bolsos, os apoios das botas e os rastros receberam retoques locais. Para evitar cintilação, conferir os materiais entre dois originais na mesma escala, separar a sombra do piso da textura da calça e alternar a exibição dos rastros. Na ampliação, a textura dos intermediários ainda é mais uniforme em alguns trechos. A aprovação do acabamento cabe ao autor.

## Avanço e giro do protagonista · v1

**Testado em amostra.** O estudo v3 de 232 × 160 px foi aprovado como referência de movimento. A [adaptação modular](../art/sprites/personagem/combo-avanco-giro-base-v1/combo-avanco-giro.pxo) preserva a célula do protagonista de 192 × 160 px. Para comparar os movimentos, usar a [prévia sincronizada](../art/sprites/personagem/combo-avanco-giro-base-v1/comparacao-v3.gif). Os valores em `preview_offset_x` pertencem à apresentação. O projeto editável mantém a animação local.

Na primeira passagem, a união do tronco com a pelve formava uma linha horizontal. Conferir a [base descoberta](../art/sprites/personagem/combo-avanco-giro-base-v1/corpo-base.gif) ajudou a corrigir a transição de luz no quadril e no pescoço. No 19, a mão livre aparecia na lateral sem que o antebraço estivesse legível. Reposicionamos o cotovelo e o punho. No 30, o corpo deixava visível um único pixel da espada. A nova projeção deixa a ponta visível à esquerda, com a mão oculta pelas costas. A camada `weapon` contém só a porção visível nesse quadro. Ao trocar o equipamento, rever a oclusão em 29–31.

Na saída do giro, o rastro do 38 tocava a borda esquerda. Reduzimos a largura do arco e conferimos os limites das 45 células. Revisar o alcance dos rastros e da lâmina separadamente. Conferir a passagem de costas e os pés também [sem efeitos](../art/sprites/personagem/combo-avanco-giro-base-v1/sem-efeitos.gif).

## Repouso com espada na mão · separar a lâmina da calça

**Testada na sequência v1, com aprovação artística pendente.** Na [referência de seis poses](../art/referencias/repouso-gemini-6/original.png), a espada oculta o tecido das duas coxas. Na primeira reconstrução, ocultar a arma revelou uma faixa diagonal de sombra na calça. A composição vestida escondia a falha.

Na [versão editável](../art/sprites/personagem/repouso-modelo-gemini-v1/repouso.pxo), a sombra foi refeita seguindo o volume de cada perna. A mão passa sobre o cabo em `arms_in_front`. Para revisar, ocultar `weapon`, examinar as coxas sobre fundo claro e recolocar a arma. Verificar a pega e a ponta na inspiração e na expiração. Conferir as solas entre o último quadro e o primeiro. Neste repouso, as botas e a calça permanecem idênticas nos oito quadros. A corrida e o pulo exigem novos encaixes por pose.

## Como registrar uma nova lição

Inclua o asset, a versão e os quadros afetados, o sintoma observável, as evidências que confirmam a causa ou a hipótese a investigar, a correção testada, o resultado, o método de prevenção e outros elementos que mereçam a mesma verificação. Marque a solução como **testada em amostra**, **validada em sequência** ou **pendente de validação**, segundo a evidência disponível. Registre a aprovação do autor quando ela ocorrer.
