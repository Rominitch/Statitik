import 'dart:async';

import 'package:flutter/material.dart';
import 'package:statitikcard/models/card/filters/poke_card_filters.dart';
import 'package:statitikcard/models/identifier/poke_card_identifier.dart';
import 'package:statitikcard/models/poke_data_navigation.dart';
import 'package:statitikcard/models/poke_expansion.dart';
import 'package:statitikcard/screens/card/card_viewer.dart';
import 'package:statitikcard/screens/card/page_cards.dart';

class WidgetCardInExpansionStats extends StatefulWidget {
  final PokeNavLanguage      _nav;
  final PokeCardFilters      stats;
  final PageCardsOptions     options;
  final StreamController?    onFilterChanged;

  const WidgetCardInExpansionStats(this._nav, this.stats, this.options, {this.onFilterChanged, super.key});

  @override
  State<WidgetCardInExpansionStats> createState() => _CardSubExtensionReportState();
}

class _CardSubExtensionReportState extends State<WidgetCardInExpansionStats> with TickerProviderStateMixin {
  late TabController tabController;

  void generateTabController() {
    tabController = TabController(length: widget.stats.stats!.countExpansionsCards.length,
        vsync: this,
        animationDuration: Duration.zero);
  }

  @override
  void initState() {
    generateTabController();

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    generateTabController();

    List<Widget> tabHeaders = [];
    List<Widget> tabPages   = [];

    if(widget.stats.isSpecific() || widget.stats.isFiltered()) {
      var subExtOrdered = List<PokeExpansion>.from(widget._nav.collection.expansions())
        ..sort((a, b) => b.outDate().compareTo(a.outDate()) );

      var s = widget.stats.stats!;
      // parse sub extension by order
      for( final expansion in subExtOrdered ) {
        var listCards = s.countExpansionsCards[expansion];
        final l = widget._nav.language;

        if(listCards != null) {
          tabHeaders.add(
              expansion.image(l, hSize: 30.0)
          );
          if( widget.options.showImage ) {
            tabPages.add(
              GridView.builder(
                  padding: const EdgeInsets.all(2),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3, crossAxisSpacing: 2, mainAxisSpacing: 2, childAspectRatio: 0.8),
                  itemCount: listCards.length,
                  itemBuilder: (context, index){
                    var idCard = listCards[index];
                    final cvId = PokeCardViewerIdentifier(expansion, idCard, specificLanguage: l);

                    return Card(color: Colors.grey[800],
                        margin: EdgeInsets.zero,
                        child: TextButton(child: widget._nav.rendering.genericCardWidget(cvId, language: l),
                          onPressed: (){
                            var card = expansion.cards.cardFromId(idCard);
                            Navigator.push(context,
                              MaterialPageRoute(builder: (context) => CardViewer.from(cvId)),
                            );
                          },
                        )
                    );
                  }
              ),
            );
          } else {
            tabPages.add(
              GridView.builder(
                  padding: const EdgeInsets.all(2),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 7, crossAxisSpacing: 2, mainAxisSpacing: 2),
                  itemCount: listCards.length,
                  itemBuilder: (context, index){
                    var idCard = listCards[index];
                    var name = expansion.cards.numberOfCard(idCard.numberId);
                    final cvId = PokeCardViewerIdentifier(expansion, idCard, specificLanguage: l);

                    return Card(color: Colors.grey[800],
                        margin: EdgeInsets.zero,
                        child: TextButton(child: Text(name, style: TextStyle(fontSize: name.length > 2 ? (name.length > 3 ? 9 : 12) : 14)),
                          onPressed: (){
                            var card = expansion.cards.cardFromId(idCard);
                            Navigator.push(context,
                              MaterialPageRoute(builder: (context) => CardViewer.from(cvId)),
                            );
                          },
                        )
                    );
                  }
              ),
            );
          }
        }
      }
    }

    return Column(
        children: [
          const SizedBox(height: 5.0),
          TabBar(
              controller: tabController,
              indicatorPadding: const EdgeInsets.all(1),
              indicator: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                color: Colors.green,
              ),
              isScrollable: true,
              tabs: tabHeaders
          ),
          const SizedBox(height: 5.0),
          Expanded(
              child: TabBarView(
                //physics: NeverScrollableScrollPhysics(),
                  controller: tabController,
                  children: tabPages
              )
          )
        ]
    );
  }
}