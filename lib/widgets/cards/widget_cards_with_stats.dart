import 'package:flutter/material.dart';
import 'package:sprintf/sprintf.dart';
import 'package:statitikcard/l10n/statitik_localizations.dart';
import 'package:statitikcard/models/card/filters/poke_card_filters.dart';
import 'package:statitikcard/models/poke_data_navigation.dart';
import 'package:statitikcard/screens/card/page_cards.dart';
import 'package:statitikcard/screens/card/page_cards_statistic.dart';
import 'package:statitikcard/widgets/cards/widget_card_in_expansion_stats.dart';

class WidgetCardWithStats extends StatefulWidget {
  final PokeNavLanguage      _nav;
  final PokeCardFilters      stats;
  final PageCardsOptions     options;

  const WidgetCardWithStats(this._nav, this.stats, this.options, {super.key});

  @override
  State<WidgetCardWithStats> createState() => _WidgetCardWithStatsState();
}

class _WidgetCardWithStatsState extends State<WidgetCardWithStats> with TickerProviderStateMixin {
  late TabController tabController;

  @override
  void initState() {
    generateTabController();

    super.initState();
  }

  void generateTabController() {
    int count = widget.stats.isSpecific() || widget.stats.isFiltered() ?
    2 : 1;
    tabController = TabController(length: count,
        animationDuration: Duration.zero,
        vsync: this);
  }

  @override
  Widget build(BuildContext context) {
    generateTabController();

    List<Widget> tabHeaders = [];
    List<Widget> tabPages   = [];

    if (widget.options.showBySubEx && (widget.stats.isSpecific() || widget.stats.isFiltered())) {
      tabHeaders.add(Padding(
        padding: const EdgeInsets.all(6.0),
        child: Text(AppLocalizations.of(context)!.ca_b11),
      ));
      tabPages.add(WidgetCardInExpansionStats(widget._nav, widget.stats, widget.options));
    }
    tabHeaders.add(Padding(
      padding: const EdgeInsets.all(6.0),
      child: Text(AppLocalizations.of(context)!.ca_b40),
    ));
    tabPages.add( PageCardsStatistic(widget._nav, widget.stats, widget.options));

    return Column(
        children: [
          if(widget.options.showTitle) Center(child: Text(sprintf(AppLocalizations.of(context)!.ca_b6, [widget.stats.stats!.nbCards()]), style: Theme.of(context).textTheme.headlineSmall)),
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
              controller: tabController,
              physics: const NeverScrollableScrollPhysics(),
              children: tabPages
            )
          )
        ]
    );
  }
}