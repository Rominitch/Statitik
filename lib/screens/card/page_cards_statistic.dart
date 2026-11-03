import 'package:flutter/material.dart';
import 'package:google_sign_in_all_platforms/google_sign_in_all_platforms.dart';
import 'package:percent_indicator/linear_percent_indicator.dart';
import 'package:statitikcard/l10n/statitik_localizations.dart';
import 'package:statitikcard/models/card/filters/poke_card_filters.dart';
import 'package:statitikcard/models/card/poke_card_type.dart';
import 'package:statitikcard/models/poke_data_navigation.dart';
import 'package:statitikcard/models/poke_language.dart';
import 'package:statitikcard/models/poke_rendering.dart';
import 'package:statitikcard/screens/card/page_cards.dart';

class PageCardsStatistic extends StatefulWidget {
  final PokeNavLanguage      _nav;
  final PokeCardFilters      stats;
  final PageCardsOptions     options;

  const PageCardsStatistic(this._nav, this.stats, this.options, {super.key});

  @override
  State<PageCardsStatistic> createState() => _PageCardsStatisticState();
}

class _PageCardsStatisticState extends State<PageCardsStatistic> {
  final double _spaceBefore = 50.0;
  final double _spaceAfter  = 30.0;

  static const List<Color> regionColors = [
    Colors.blue, Colors.red, Colors.green, Colors.brown,
    Colors.amber, Colors.brown, Colors.deepPurpleAccent, Colors.teal
  ];

  Widget createCountWidget(int value) {
    return SizedBox(width: _spaceAfter,child: Text(value.toString(), style: TextStyle(fontSize: ((value >= 1000) ? 10.0 : 14.0))),
    );
  }

  Widget rarityPanel([bool isDesktop=true]) {
    final s = widget.stats.stats!;
    double count = s.nbCards().toDouble();

    final filteredRarities = [];
    final rarities = widget._nav.language.location() == CardLocation.Asie
        ? widget._nav.collection.japanRarity() : widget._nav.collection.worldRarity();
    for (final rarity in rarities) {
      if(s.countRarity[rarity] != null) {
        filteredRarities.add(rarity);
      }
    }

    final list = ListView.builder(
      primary: isDesktop ? null : false,
      shrinkWrap: !isDesktop,
      itemCount: filteredRarities.length,
      itemBuilder: (BuildContext context, int index) {
        final rarity = filteredRarities[index];
        final value  = s.countRarity[rarity]!;
        final r = value.toDouble();
        return Row(
            children: [
              Container(
                  height: 23.0,
                  alignment: Alignment.centerLeft,
                  width: _spaceBefore,
                  child: Row(
                      children: widget._nav.rendering.imageRarity(rarity)
                  )
              ),
              Expanded(child:
              LinearPercentIndicator(
                lineHeight: 8.0,
                percent: ( r / count).clamp(0.0, 1.0),
                progressColor: rarity.color,
              )
              ),
              createCountWidget(value)
            ]
        );
      }
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: PokeRendering.spacing,
      children: [
        Text(AppLocalizations.of(context)!.ca_b10, style: Theme.of(context).textTheme.headlineSmall),
        isDesktop ? Expanded( child: list ) : list
      ],
    );
  }

  Widget typePanel([bool isDesktop=true]) {
    final s = widget.stats.stats!;
    final count = s.nbCards().toDouble();

    final filteredType = [];
    for (final type in orderedType) {
      if(s.countType[type] != null) {
        filteredType.add(type);
      }
    }
    final list = ListView.builder(
      primary: isDesktop ? null : false,
      shrinkWrap: !isDesktop,
      itemCount: filteredType.length,
      itemBuilder: (BuildContext context, int index) {
        var type  = filteredType[index];
        var value = s.countType[type]!;
        var r = value.toDouble();
        return Row(
            children: [
              Container(alignment: Alignment.centerLeft, width: _spaceBefore, height: 25.0, child: getImageType(type)),
              Expanded(child: LinearPercentIndicator(
                lineHeight: 8.0,
                percent: ( r / count).clamp(0.0, 1.0),
                progressColor: typeColors[type.index],
              )),
              createCountWidget(value)
            ]
        );
      }
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: PokeRendering.spacing,
      children: [
        Text(AppLocalizations.of(context)!.ca_b9, style: Theme.of(context).textTheme.headlineSmall),
        isDesktop ? Expanded( child: list ) : list
      ]
    );
  }

  Widget markerPanel([bool isDesktop=true]) {
    final s = widget.stats.stats!;
    final count = s.nbCards().toDouble();

    final list = ListView.builder(
      primary: isDesktop ? null : false,
      shrinkWrap: !isDesktop,
      itemCount: s.countMarker.entries.length,
      itemBuilder: (BuildContext context, int index) {
        var item = s.countMarker.entries.elementAt(index);
        var r = item.value.toDouble();
        return Row(
            children: [ Container(alignment: Alignment.centerLeft, width: _spaceBefore, child: item.key.icon(widget._nav.language, height: 15.0)),
              Expanded(child: LinearPercentIndicator(
                lineHeight: 8.0,
                percent: ( r / count).clamp(0.0, 1.0),
                progressColor: item.key.color(),
              )),
              createCountWidget(item.value)
            ]
        );
      }
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: PokeRendering.spacing,
      children: [
        Text(AppLocalizations.of(context)!.ca_b7, style: Theme.of(context).textTheme.headlineSmall),
        isDesktop ? Expanded( child: list ) : list
      ]
    );
  }

  Widget regionPanel([bool isDesktop=true]) {
    final s = widget.stats.stats!;
    final count = s.nbCards().toDouble();

    final list = ListView.builder(
      primary: isDesktop ? null : false,
      shrinkWrap: !isDesktop,
      itemCount: s.countRegion.length,
      itemBuilder: (BuildContext context, int index) {
        final info   = s.countRegion.entries.elementAt(index);
        final region = info.key;
        final stat   = info.value;
        return Row(
          children: [ SizedBox(width: _spaceBefore, child: Text(widget._nav.language.label(region)!, style: const TextStyle(fontSize: 10.0))),
            Expanded(child: LinearPercentIndicator(
              lineHeight: 8.0,
              percent: (stat / count).clamp(0.0, 1.0),
              progressColor: regionColors[index],
            )),
            createCountWidget(stat),
          ]
        );
      }
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: PokeRendering.spacing,
      children: [
        Text(AppLocalizations.of(context)!.ca_b8, style: Theme.of(context).textTheme.headlineSmall),
        isDesktop ? Expanded( child: list ) : list
      ]
    );
  }

  Widget desktopPage()
  {
    final s = widget.stats.stats!;
    return Row(
      spacing: PokeRendering.spacing,
      children: [
        if(widget.options.showByRarity) Expanded(child: rarityPanel()),
        if(widget.options.showByType)   Expanded(child: typePanel()),
        if(widget.options.showByMarker && s.countMarker.isNotEmpty) Expanded(child: markerPanel()),
        if(widget.options.showByRegion && s.countRegion.isNotEmpty) Expanded(child: regionPanel())
      ]
    );
  }

  Widget mobilePage()
  {
    final s = widget.stats.stats!;
    return SingleChildScrollView(
      child: Column(
        spacing: PokeRendering.spacing,
        children: [
          if(widget.options.showByRarity) rarityPanel(false),
          if(widget.options.showByType)   typePanel(false),
          if(widget.options.showByMarker && s.countMarker.isNotEmpty) markerPanel(false),
          if(widget.options.showByRegion && s.countRegion.isNotEmpty) regionPanel(false)
        ]
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, boxConstraint) {
        return (boxConstraint.maxWidth > 500 && !isMobile)
          ? desktopPage()
          : mobilePage();
      }
    );
  }
}
