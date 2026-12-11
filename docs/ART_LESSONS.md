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
| Fechar a gola nas demais poses, ajustar sombras e dobras e limpar o tecido atrás dos braços | A [regata v6](../art/sprites/personagem/combo-modular-cortes-v5/combo-modular-v6-regata.pxo) foi ajustada diretamente no Pixelorama. Os 33 quadros foram inspecionados e o combo foi reproduzido com cabelo e espada visíveis. A aprovação visual do autor está pendente. | Conferir a continuidade do acabamento com a prévia do combo antes dos efeitos. |
| Comparar a mesma pose entre tags para localizar saltos na roupa | Os quadros 8 e 9 tinham a mesma pose corporal, mas o desenho da regata mudava na troca de ataque. Na v6, a regata é idêntica nos dois quadros. A sobreposição do cós no quadro 9 exige uma revisão própria da calça. | Compare a base e cada peça isoladamente nas passagens de estado. Sempre confira a composição após igualar uma camada. |
| Redesenhar a regata do repouso com a base corporal visível | Na v6, o quadro 1 ainda tinha uma borda de tecido sobre o braço que lembrava uma manga curta, e a barra se perdia no cós. Na [amostra v7](../art/sprites/personagem/combo-modular-cortes-v5/combo-modular-v7-regata-q01.pxo), a cava foi reconstruída ao redor do deltoide e a barra recebeu sombra de contato. Testado apenas no quadro 1, com avaliação do autor pendente. | Inspecione também os quadros estáticos usados como referência de repouso. Confira a cava e a barra em escala de jogo e com ampliação antes de aplicar o desenho a outras poses. |
| Transferir para calça e botas a separação de volumes e materiais observada no modelo B | Princípio observado na referência. A aplicação sistemática aos sprites do projeto segue por validar. | Comparar quadril, dobra do joelho, boca da bota e apoio do pé em poses abertas, flexionadas e em movimento. |

### Prevenção

1. Abra a pose vinculada ao `body_base` e confira a posição dos ombros, do peitoral, das costelas, da cintura e do quadril antes de desenhar.
2. Desenhe a peça no Pixelorama seguindo esses pontos, os planos perto e longe e a rotação do tronco. Faça a alça pousar no ombro e determine em que lado da cava cada braço passa.
3. Alterne camadas e compare contra a silhueta. Confirme que as costas estão cobertas onde o desenho prevê, que o tecido não invade o deltoide ou o antebraço e que a barra encontra o cós.
4. Revise o movimento. Preste atenção a cintilação, faixas de pele que aparecem em um único quadro e mudanças súbitas de alça, textura e volume ao passar para outra pose.

## Outros problemas já registrados

| Observação | Evidência e correção registrada | Prevenção |
| --- | --- | --- |
| Identidade e volume mudavam entre ataques, corrida, pulo, parede e esquiva | O teste em jogo levou à unificação pelo modelo do combo v4. O visual atualizado de 44 quadros foi aprovado. A entrada da corrida v3 é uma revisão adicional ainda aberta na checklist. | Compare repouso, locomoção e combate lado a lado, na mesma escala. Use ombros, braços, rabo de cavalo e botas como pontos de referência. |
| Salto de luminosidade entre poses | A diferença já era visível nas folhas de arte. Foram aproximados tons de pele e destaques da regata na corrida e na frenagem v3. O resultado segue em avaliação. | Compare paleta, material e direção de luz antes de atribuir o salto à integração. Valide também a troca entre estados. |
| A espada torcia ou saltava entre poses e a ação parecia estocada em cortes | No combo anterior, o histórico registra transição incompleta entre quadros 19–21, lâmina e cabo desalinhados no 22 e conflito de sobreposição com o cabelo. A varrida refinada acrescentou poses intermediárias com lâmina reta. A espada do combo modular também foi aprovada em camada própria. | Confira a trajetória sem rastro, do cabo à ponta. Mantenha pegada e apoio coerentes. Use `arms_in_front` para dedos sobre o cabo e confira a sobreposição do cabelo. |
| Golpes desconectados ou com pouco peso | Foram definidos passos, transferência de peso e poses de saída que preparam o próximo corte. O corpo-base do combo modular foi aprovado com transições compartilhadas e recuperações próprias para ações isoladas. | Procure poses intermediárias entre mudança de direção, execução e desaceleração. Compare os pés, quadril, mãos e trajetória antes de aprovar o encadeamento. |
| Mudança brusca ao parar, aterrissar ou sair da parede | Frenagem, aterrissagem e rebote ganharam poses intermediárias e tiveram prévias aprovadas. No teste, o bloco baixo acionou brevemente a pose de parede. A correção deste comportamento depende da integração. | Teste as emendas com a pose neutra, o primeiro contato no chão e a virada ainda no apoio de parede. Encaminhe ao responsável pelo código quando o defeito for a seleção do estado em jogo. |
| Bainha e arma precisam ter estados coerentes | A direção aprovada mantém a espada embainhada na locomoção. O cabo deve desaparecer da abertura quando a espada estiver na mão. | Compare o instante do saque em composição e esconda a arma para conferir a bainha e a silhueta restantes. |

Os estados oficiais, versões e aprovações continuam na [checklist de produção](../art/CHECKLIST.md).

## Como registrar uma nova lição

Inclua o asset, a versão e os quadros afetados, o sintoma observável, as evidências que confirmam a causa ou a hipótese a investigar, a correção testada, o resultado, o método de prevenção e outros elementos que mereçam a mesma verificação. Marque a solução como **testada em amostra**, **validada em sequência** ou **pendente de validação**, segundo a evidência disponível. Registre a aprovação do autor quando ela ocorrer.
