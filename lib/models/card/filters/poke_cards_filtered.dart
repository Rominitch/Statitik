import 'package:statitikcard/models/card/poke_card_type.dart';
import 'package:statitikcard/models/identifier/poke_card_identifier.dart';
import 'package:statitikcard/models/poke_expansion.dart';
import 'package:statitikcard/models/poke_marker.dart';
import 'package:statitikcard/models/poke_rarity.dart';
import 'package:statitikcard/models/poke_region.dart';

class PokeCardsFiltered {
  int count = 0;

  Map<PokeRegion, int>             countRegion = {};
  Map<PokeExpansion, List<PokeCardIdentifier>> countExpansionsCards = {};
  Map<PokeMarker, int>             countMarker = {};
  Map<PokeRarity, int>             countRarity = {};
  Map<PokeCardType, int>           countType   = {};

  bool hasData() {
    return countExpansionsCards.isNotEmpty;
  }

  int nbCards() {
    return count;
  }

  void add(PokeExpansion se, PokeCardIdentifier idCard) {
    count += 1;

    final card = se.cards.cardFromId(idCard);
    final d = card.card;
    for(final pokemon in d.title.title) {
      if(pokemon.region != null) {
        countRegion[pokemon.region!] = countRegion[pokemon.region!] != null ? countRegion[pokemon.region!]! + 1 : 1;
      }
    }
    countRarity[card.rarity] = countRarity[card.rarity] != null ? countRarity[card.rarity]! + 1 : 1;
    countType[d.type]        = countType[d.type]        != null ? countType[d.type]!        + 1 : 1;
    if(countExpansionsCards[se] != null) {
      countExpansionsCards[se]!.add(idCard);
    } else {
      countExpansionsCards[se] = [idCard];
    }
    for (final marker in d.markers.markers()) {
      countMarker[marker] = countMarker[marker] != null ? countMarker[marker]! + 1 : 1;
    }
  }
}