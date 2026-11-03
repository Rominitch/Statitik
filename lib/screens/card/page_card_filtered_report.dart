import 'package:flutter/material.dart';
import 'package:statitikcard/l10n/statitik_localizations.dart';
import 'package:statitikcard/models/card/poke_card_subject.dart';
import 'package:statitikcard/models/card/filters/poke_card_filters.dart';
import 'package:statitikcard/models/card/filters/poke_cards_filtered.dart';
import 'package:statitikcard/models/identifier/poke_card_identifier.dart';
import 'package:statitikcard/models/poke_data_navigation.dart';
import 'package:statitikcard/screens/card/page_cards.dart';
import 'package:statitikcard/screens/wizard/wizard_select_title_name.dart';
import 'package:statitikcard/services/environment.dart';
import 'package:statitikcard/services/time_report.dart';
import 'package:statitikcard/services/tools.dart';
import 'package:statitikcard/widgets/cards/widget_cards_with_stats.dart';

class PageCardsFilteredReport extends StatefulWidget {
  final PokeNavLanguage  _nav;
  final PageCardsOptions options;

  const PageCardsFilteredReport(this._nav, this.options, {super.key});

  @override
  State<PageCardsFilteredReport> createState() => _PageCardsFilteredReportState();
}

class _PageCardsFilteredReportState extends State<PageCardsFilteredReport> {
  final PokeCardFilters _filterData = PokeCardFilters();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<PokeCardsFiltered>(
        future: computeStats(),
        builder: (BuildContext context, AsyncSnapshot<PokeCardsFiltered> snapshot){
          if(snapshot.hasData) {
            _filterData.stats = snapshot.data;
            if( _filterData.hasStats() ) {
              String title = _filterData.specificCard != null
                  ? _filterData.specificCard!.name(widget._nav.language)!
                  : AppLocalizations.of(context)!.ca_b3;;
              return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Card(
                            child: TextButton(
                              onPressed: () {
                                _filterData.specificCard = null;
                                _filterData.stats        = null;

                                final nav = PokeNavAdmin(widget._nav.collection,
                                    widget._nav.rendering,
                                    Environment.instance.pkDB(),
                                    widget._nav.language);
                                WizardSelectTitleName.select(context, nav, ListInfo.PokemonAndTrainer,
                                    (selectedTitle) {
                                  setState(() {
                                    _filterData.specificCard = selectedTitle;
                                  });
                                });
                              },
                              child: Text( title ),
                            ),
                          ),
                        ),
                        Card(
                          color: _filterData.isFiltered() ? Colors.green : Colors.grey[700],
                          child: TextButton(
                            onPressed: () {
                              _filterData.stats = null;
                              //TODO: a migrer
                              /*
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (context) => CardFilterSelector(widget.language, _filterData)),
                              ).then((value) {
                                setState(() {});
                              });
                               */
                            },
                            child: Text(AppLocalizations.of(context)!.ca_b4),
                          ),
                        ),
                      ],
                    ),
                    (_filterData.stats!.hasData()) ?
                    Expanded(
                      child: Card(child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: WidgetCardWithStats(widget._nav, _filterData, widget.options))
                      ),
                    )
                        : Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: drawNothing(context, 's_b1'),
                    )
                  ]
              );
            }
            else {
              return drawLoading(context);
            }
          }
          else {
            return drawLoading(context);
          }
        }
    );
  }

  Future<PokeCardsFiltered> computeStats() async {
    return Future(() {
      var time = TimeReport();
      var stats = PokeCardsFiltered();
      for (final subExt in widget._nav.collection.expansions()) {
        if( subExt.location() == widget._nav.language.location()
            && subExt.cards.isValid() ) {
          int id=0;
          for (final cards in subExt.cards.cards) {
            for (final singleCard in cards) {
              if( _filterData.isSelected(singleCard) ) {
                stats.add(subExt, PokeCardIdentifier.from([0, id, 0]));
              }
            }
            id += 1;
          }
          // TODO: parsing other cards
        }
      }
      time.tick("After filter query");
      return stats;
    });
  }
}