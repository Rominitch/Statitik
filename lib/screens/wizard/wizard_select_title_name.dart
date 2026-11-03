
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:google_sign_in_all_platforms/google_sign_in_all_platforms.dart';
import 'package:statitikcard/l10n/statitik_localizations.dart';
import 'package:statitikcard/models/poke_data_navigation.dart';
import 'package:statitikcard/models/poke_identifier.dart';
import 'package:statitikcard/models/poke_language.dart';
import 'package:statitikcard/widgets/widget/widget_selector_name_list.dart';

enum ListInfo {
  Pokemon,
  Trainer,
  Effect,
  EffectDescription,
  PokemonAndTrainer
}

class WizardSelectTitleName extends StatefulWidget {
  final PokeNavAdmin _navAdmin;
  final ListInfo     _kindList;

  const WizardSelectTitleName(this._navAdmin, this._kindList, {super.key});

  @override
  State<WizardSelectTitleName> createState() => _WizardSelectTitleNameState();

  static void select(BuildContext context, PokeNavAdmin navAdmin, ListInfo kindList, Function(dynamic selectedTitle) afterSelectName) {
    if(isMobile) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) =>
          WizardSelectTitleName( navAdmin, kindList)),
      ).then((idDB) {
        afterSelectName( idDB );
      });
    } else {
      showDialog(context: context, builder:
        (BuildContext context) {
          return SimpleDialog(
            titlePadding: EdgeInsets.zero,
            contentPadding: EdgeInsets.all(8.0),
            insetPadding: const EdgeInsets.symmetric(horizontal: 0),
            children: [
              SizedBox(
                width: min(MediaQuery.of(context).size.width-50, 500),
                height: MediaQuery.of(context).size.height-50,
                child: WizardSelectTitleName( navAdmin, kindList ))
            ]
          );
        }
      ).then((idDB) {
        afterSelectName( idDB );
      });
    }
  }
}

class _WizardSelectTitleNameState extends State<WizardSelectTitleName> with TickerProviderStateMixin {

  late TabController panelController;

  @override
  void initState() {
    panelController = TabController(length: 2, initialIndex: 0,
        vsync: this,
        animationDuration: Duration.zero
    );
    super.initState();
  }

  Widget pokemon() {
    return WidgetSelectorNameList(widget._navAdmin, widget._navAdmin.collection.pokemons(), multiLangue: true);
  }

  Widget trainer() {
    return WidgetSelectorNameList(widget._navAdmin, widget._navAdmin.collection.otherCards(), multiLangue:true,
        addNewData: (String newText, PokeLanguage langue) async {
          PokeIdentifier? newId;
          await widget._navAdmin.database.transactionR( (connection) async
          {
            newId = await widget._navAdmin.collection.addNewDresseurObjectName(connection, newText, langue);
            return true;
          }
          );
          return newId;
        }
    );
  }

  @override
  Widget build(BuildContext context) {
    switch( widget._kindList ) {
      case ListInfo.Pokemon :
        return pokemon();
      case ListInfo.Trainer :
        return trainer();
      case ListInfo.Effect :
        return WidgetSelectorNameList(widget._navAdmin, widget._navAdmin.collection.effectNames());
      case ListInfo.EffectDescription :
        return WidgetSelectorNameList(widget._navAdmin, widget._navAdmin.collection.descriptions());
      case ListInfo.PokemonAndTrainer:
        {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TabBar(
                  controller: panelController,
                  tabAlignment: TabAlignment.fill,
                  padding: EdgeInsets.all(8.0),
                  indicatorPadding: const EdgeInsets.all(1),
                  indicator: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    color: Colors.green,
                  ),
                  tabs: [
                    Text( AppLocalizations.of(context)!.ca_b0, style: Theme.of(context).textTheme.titleLarge ),
                    Text( AppLocalizations.of(context)!.ca_b1, style: Theme.of(context).textTheme.titleLarge )
                  ],
                ),
              ),
              Expanded(
                child: TabBarView(
                  physics: const NeverScrollableScrollPhysics(),
                  controller: panelController,
                  children: [ pokemon(), trainer() ]
                ),
              ),
            ]
          );
        }
    }
  }
}
