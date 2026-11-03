import 'package:flutter/material.dart';
import 'package:statitikcard/models/card/filters/poke_cards_filtered.dart';
import 'package:statitikcard/models/card/poke_card_design.dart';
import 'package:statitikcard/models/card/poke_card_in_expansion.dart';
import 'package:statitikcard/models/card/poke_card_subject.dart';
import 'package:statitikcard/models/card/poke_card_type.dart';
import 'package:statitikcard/models/poke_design.dart';
import 'package:statitikcard/models/poke_marker.dart';
import 'package:statitikcard/models/poke_rarity.dart';
import 'package:statitikcard/models/poke_region.dart';
import 'package:statitikcard/services/models/models.dart';

class PokeCardFilters {
  static RangeValues defaultLife         = RangeValues(minLife.toDouble(), maxLife.toDouble());
  static RangeValues defaultWeakness     = RangeValues(minWeakness.toDouble(), maxWeakness.toDouble());
  static RangeValues defaultResistance   = RangeValues(minResistance.toDouble(), maxResistance.toDouble());
  static RangeValues defaultAttack       = RangeValues(minAttackPower.toDouble(), maxAttackPower.toDouble());
  static RangeValues defaultEnergyAttack = RangeValues(minAttackEnergy.toDouble(), maxAttackEnergy.toDouble());

  CardTitle?            specificCard;
  PokeMarkers           filter = PokeMarkers([]);
  PokeRegion?           filterRegion;
  PokeCardsFiltered?    stats;
  List<PokeCardType>    types    = [];
  List<PokeRarity>      rarities = [];
  List<PokeCardDesign>  designs  = [];
  List<ArtFormat>       arts     = [];

  //MultiLanguageString? effectName;

  // Attack
  PokeCardType?   attackType   = PokeCardType.unknown;
  RangeValues     attackEnergy = defaultEnergyAttack;
  RangeValues     attackPower  = defaultAttack;
  List<DescriptionEffect> effects = [];

  // Pokémon card
  RangeValues     life           = defaultLife;
  PokeCardType    weaknessType   = PokeCardType.unknown;
  RangeValues     weakness       = defaultWeakness;
  PokeCardType    resistanceType = PokeCardType.unknown;
  RangeValues     resistance     = defaultResistance;

  bool isSelected(PokeCardInExpansion card){
    bool select = true;
    if(specificCard != null) {
      select = false;
      for(var n in card.card.title.title) {
        select |= (n.name == specificCard);
      }
    }
    if(select && hasRegionFilter()) {
      select = false;
      for(var n in card.card.title.title) {
        select |= (n.region == filterRegion);
      }
    }
    if(select && hasMarkersFilter()) {
      select = false;
      for (var marker in filter.markers()) {
        select |= card.card.markers.markers().contains(marker);
      }
    }
    if(select && types.isNotEmpty) {
      select = types.contains(card.card.type);
    }
    if(select && rarities.isNotEmpty) {
      select = rarities.contains(card.rarity);
    }
    if(select && life != defaultLife) {
      select = life.start.round() <= card.card.life && card.card.life <= life.end.round();
    }
    if(select && (resistance != defaultResistance || resistanceType != PokeCardType.unknown)) {
      select = card.card.resistance != null;
      if(select) {
        var res = card.card.resistance!;
        if(resistanceType != PokeCardType.unknown) {
          select = res.energy == resistanceType;
        }
        if(select && resistance != defaultResistance) {
          select = resistance.start.round() <= res.value && res.value <= resistance.end.round();
        }
      }
    }
    if(select && (weakness != defaultWeakness || weaknessType != PokeCardType.unknown)) {
      select = card.card.weakness != null;
      if(select) {
        var weak = card.card.weakness!;
        if(weaknessType != PokeCardType.unknown) {
          select = weak.energy == weaknessType;
        }
        if(select && weakness != defaultWeakness) {
          select = weakness.start.round() <= weak.value && weak.value <= weakness.end.round();
        }
      }
    }

    if(select && designs.isNotEmpty) {
      select = false;
      for(var subImages in card.setInfo.values) {
        if(select) {
          break;
        }
        for(var design in subImages) {
          if(select) {
            break;
          }
          for(var designFilter in designs) {
            if(designFilter.design == design.design && designFilter.art == design.art) {
              select = true;
              break;
            }
          }
        }
      }
    }
    if(select && arts.isNotEmpty) {
      select = false;
      for(var subImages in card.setInfo.values){
        if(select) {
          break;
        }
        for(var design in subImages) {
          if(select) {
            break;
          }
          for(var art in arts) {
            if(art == design.art) {
              select = true;
              break;
            }
          }
        }
      }
    }

    if(select && hasAttackFilter()) {
      List<TriState> count = List.filled(4, TriState());
      List<bool> checkDescriptions = List.filled(effects.length, false);

      if(card.card.cardEffects.effects.isNotEmpty) {
        // Parse each effect to find filter item at least one time.
        //card.data.cardEffects.effects.forEach((effect) {
        for(var effect in card.card.cardEffects.effects) {
          if(attackType != PokeCardType.unknown) {
            count[0].set(effect.attack.contains(attackType));
          }
          if(attackEnergy != defaultEnergyAttack) {
            var attackCount = effect.attack.length;
            count[1].set(attackEnergy.start.round() <= attackCount && attackCount <= attackEnergy.end.round());
          }
          if(attackPower != defaultAttack) {
            count[2].set(attackPower.start.round() <= effect.power && effect.power <= attackPower.end.round());
          }
          //Todo: Migrate
          /*
          if(effects.isNotEmpty) {
            if(effect.description != null) {
              // Check we find at least each effect demanded (on the card).
              int idDes = 0;
              for (var e in effects) {
                checkDescriptions[idDes] |=
                    effect.description!.description.contains(e);
                idDes += 1;
              }
              // Compile all result
              bool allCheck = true;
              for (var element in checkDescriptions) {
                allCheck &= element;
              }
              count[3].set(allCheck);
            } else {
              count[3].set(false);
            }
          }
          */
        }
        //});

        // Compile final result
        select = true;
        for(var value in count) {
          select &= value.isCheck();
        }
      } else {
        select = false;
      }
    }
    return select;
  }

  bool isSpecific() {
    return specificCard != null;
  }

  bool isFiltered() {
    return hasMarkersFilter() || hasRegionFilter()
        || hasTypeRarityFilter() || hasGeneralityFilter()
        || hasAttackFilter() || hasDesignFilter();
  }

  bool hasStats() {
    return stats != null;
  }

  bool hasRegionFilter() {
    return filterRegion != null;
  }
  void clearRegionFilter() {
    filterRegion = null;
  }
  bool hasTypeRarityFilter() {
    return types.isNotEmpty || rarities.isNotEmpty;
  }
  void clearTypeRarityFilter() {
    types.clear();
    rarities.clear();
  }

  bool hasDesignFilter() {
    return designs.isNotEmpty || arts.isNotEmpty;
  }
  void clearDesignFilter() {
    designs.clear();
    arts.clear();
  }

  bool hasMarkersFilter() {
    return filter.markers().isNotEmpty;
  }
  void clearMarkersFilter() {
    filter.markers().clear();
  }

  bool hasWeaknessFilter() {
    return weaknessType != PokeCardType.unknown
        || weakness != defaultWeakness;
  }

  bool hasResistanceFilter() {
    return resistanceType != PokeCardType.unknown
        || resistance != defaultResistance;
  }

  bool hasGeneralityFilter() {
    return hasWeaknessFilter()
        || hasResistanceFilter()
        || life != defaultLife;
  }

  void clearGeneralityFilter() {
    life           = defaultLife;
    weaknessType   = PokeCardType.unknown;
    weakness       = defaultWeakness;
    resistanceType = PokeCardType.unknown;
    resistance     = defaultResistance;
  }

  bool hasAttackFilter() {
    return attackType != PokeCardType.unknown
        || attackEnergy != defaultEnergyAttack
        || attackPower != defaultAttack
        || effects.isNotEmpty;
  }

  void clearAttackFilter() {
    attackType   = PokeCardType.unknown;
    attackEnergy  = defaultEnergyAttack;
    attackPower  = defaultAttack;
    effects.clear();
  }
}