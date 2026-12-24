# Necromancia e Cura contra Mortos-vivos

Zumbi Serviçal e Carniçal são do tipo Morto-vivo. Toda Cura aplicada a uma criatura desse tipo causa o mesmo valor de dano mágico: ignora Armadura, não provoca contra-ataque e pode ser anulada por Antimagia. Não restaura vida nem remove Veneno. Quando causa dano, ativa a Devoção de quem usou a Cura; se o dano for anulado, não ativa. Amplificar não aumenta o valor convertido de Cura. Bônus de atributos, como +1 de vida de Chamado ou Cultivo, continuam sendo bônus e não são convertidos em dano.

Habilidades Cura e Luz Restauradora podem atingir Mortos-vivos aliados ou inimigos, inclusive com vida cheia. Alvos vivos continuam sendo apenas aliados feridos/envenenados ou o próprio castelo ferido. Custos e esgotamento continuam normais. Reconstrução continua limitada ao próprio castelo e Muralhas aliadas; se uma Muralha tiver tipo Morto-vivo, sua restauração também se converte em dano.

**Necromante do Véu**: facção Necrópole, tipo Humano, custo 4, ataque 2, vida 4. Ela não conta como Monstro.

- **Chamado**: se um Humano aliado ou inimigo morreu nesta partida, invoque um Carniçal 3/2 se houver espaço após a Necromante entrar.

**Carniçal**: Morto-vivo 3/2 da Necrópole. Entra esgotado e é exclusivo de invocações.

Mortes de Humanos de ambos os lados contam, inclusive a da própria Necromante. Uma vez satisfeita, a condição vale até o fim da partida.

A receita Horda das Brumas da IA inclui duas Necromantes no lugar dos Familiares Rúnicos. Decks salvos permanecem preservados.

Validação: `tests/test_necromancy.gd` verifica Cura ofensiva, Armadura, Antimagia, Veneno, Devoção, custos, prontidão, IA, exceção de composição, mortes, invocação e campo cheio. Artes geradas com imagegen, prompts em `art-prompts/necromancer-and-ghoul.md`.
