
import 'package:flutter/material.dart';
import 'package:statitikcard/l10n/statitik_localizations.dart';
import 'package:statitikcard/models/poke_data_navigation.dart';

import 'package:statitikcard/screens/card/page_card_filtered_report.dart';

class PageCardsOptions {
  bool showImage = false;

  bool showTitle    = true;
  bool showByRarity = true;
  bool showByType   = true;
  bool showByMarker = true;
  bool showByRegion = true;
  bool showBySubEx  = true;

  PageCardsOptions({showByRarity = true, showBySubEx = true, showTitle = true, showByType = true});
}

class PageCards extends StatefulWidget {
  final PokeNavLanguage _nav;
  const PageCards(this._nav, {super.key});

  @override
  State<PageCards> createState() => _PageCardsState();
}

class _PageCardsState extends State<PageCards> with TickerProviderStateMixin {
  PageCardsOptions options = PageCardsOptions();
  late TabController tabController;

  @override
  void initState() {
    tabController = TabController(
        length: widget._nav.collection.languages().length,
        animationDuration: Duration.zero,
        vsync: this
    );

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    List<Widget> tabHeaders = [];
    List<Widget> tabPages   = [];
    widget._nav.collection.languages().forEach((language) {
      tabHeaders.add(Padding(
        padding: const EdgeInsets.all(8.0),
        child: language.barIcon(),
      ));

      final localNav = PokeNavLanguage(widget._nav.collection, widget._nav.rendering, language);
      tabPages.add(PageCardsFilteredReport(localNav, options));
    });

    return Scaffold(
        appBar: AppBar(
            title: Center(
              child: Text( AppLocalizations.of(context)!.ca_t0, style: Theme.of(context).textTheme.displaySmall),
            ),
            actions: <Widget>[
              Padding(
                  padding: const EdgeInsets.only(right: 20.0),
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        options.showImage = !options.showImage;
                      });
                    },
                    child: Icon(
                      options.showImage ? Icons.image_outlined : Icons.text_snippet_outlined,
                      size: 26.0,
                    ),
                  )
              ),
            ]
        ),
        body: SafeArea(
            child: Column(
              children: [
                TabBar(
                    controller: tabController,
                    indicatorPadding: const EdgeInsets.all(1),
                    indicator: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      color: Colors.green,
                    ),
                    tabs: tabHeaders
                ),
                Expanded(
                    child: TabBarView(
                        physics: const NeverScrollableScrollPhysics(),
                        controller: tabController,
                        children: tabPages
                    )
                )
              ],
            )
        )
    );
  }
}


