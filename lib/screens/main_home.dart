import 'dart:io';

import 'package:flutter/material.dart';

import 'package:statitikcard/l10n/statitik_localizations.dart';
import 'package:statitikcard/models/poke_data_navigation.dart';
import 'package:statitikcard/models/poke_language.dart';

import 'package:statitikcard/screenOld/options.dart';
import 'package:statitikcard/screenOld/PokeSpace/pokespace_connexion.dart';
import 'package:statitikcard/screenOld/widgets/news_dialog.dart';
import 'package:statitikcard/screens/admin/page_admin_menu.dart';
import 'package:statitikcard/screens/card/page_cards.dart';
import 'package:statitikcard/screens/page_expansions.dart';
import 'package:statitikcard/screens/products/page_products_explorer.dart';
import 'package:statitikcard/services/news.dart';
import 'package:statitikcard/services/environment.dart';
import 'package:statitikcard/services/statitik_font_icons.dart';

class NavigationData {
  final String  label;
  final IconData icon;

  const NavigationData({required this.icon, required this.label});
}

class MainHome extends StatefulWidget {
  const MainHome({super.key});

  @override
  State<MainHome> createState() => _MainHomeState();
}

class _MainHomeState extends State<MainHome> with TickerProviderStateMixin {
  int _selectedIndex = 1;

  List<News> _news = [];

  List<NavigationData> navigation(BuildContext context) {
    return [
      NavigationData(
        icon: Icons.add_chart,
        label: AppLocalizations.of(context)!.h_t0,
      ),
      NavigationData(
        icon: Icons.insert_chart_outlined_rounded,
        label: AppLocalizations.of(context)!.h_t1,
      ),
      NavigationData(
        icon: StatitikFont.font01Pokecard,
        label: AppLocalizations.of(context)!.h_t3,
      ),
      NavigationData(
        icon: Icons.card_giftcard,
        label: AppLocalizations.of(context)!.h_t5,
      ),
      NavigationData(
        icon: Icons.settings,
        label: AppLocalizations.of(context)!.h_t2,
      ),
      if(Environment.instance.isAdministrator() && Platform.isWindows)
        NavigationData(
          icon: Icons.admin_panel_settings_outlined,
          label: AppLocalizations.of(context)!.h_t4,
        )
    ];
  }

  @override
  Widget build(BuildContext context) {
    if (_news.isNotEmpty) {
      showDialog(
          context: context,
          builder: (BuildContext context) {
            return createNewDialog(context, _news);
          }
      ).whenComplete( (){
          _news = [];
        }
      );
    }
    final locale = Localizations.localeOf(context);
    final l = Environment.instance.pkCollection().language( Language.fromLocale(locale) );
    PokeNavLanguage navL = PokeNavLanguage(Environment.instance.pkCollection(), Environment.instance.pkRendering(), l);

    final widgetOptions = [
      const DrawHomePage(),
      const PageExpansions(),
      PageCards(navL),
      PageProductsExplorer.view(Environment.instance.pkCollection(), Environment.instance.pkRendering()),
      const OptionsPage(),
      if(Environment.instance.isAdministrator())
        PageAdminMenu(Environment.instance.pkCollection(), Environment.instance.pkRendering(), Environment.instance.pkDB()),
    ];

    final nav = navigation(context);
    return LayoutBuilder(builder: (context, constraints) {
      if( !Platform.isWindows || constraints.minWidth < 500 ) {
        return Scaffold(
          bottomNavigationBar: NavigationBar(
            onDestinationSelected: (int index) {
              setState(() {
                _selectedIndex = index;
              });
            },
            indicatorColor: Colors.amber,
            selectedIndex: _selectedIndex,
            destinations: List<NavigationDestination>.generate(nav.length,
                (id){
                  final item = nav[id];
                  return NavigationDestination(icon: Icon(item.icon), label: item.label);
                },)
          ),
          body: SafeArea(
            child: widgetOptions[_selectedIndex]
          )
        );
      } else {
        return Scaffold(
          body: SafeArea(
            child: Row(
              children: [
                NavigationRail(
                  destinations: List<NavigationRailDestination>.generate(nav.length,
                  (id) {
                    final item = nav[id];
                    return NavigationRailDestination(icon: Icon(item.icon), label: Text(item.label));
                  }),
                  labelType: NavigationRailLabelType.all,
                  selectedIndex: _selectedIndex,
                  onDestinationSelected: (int index) {
                    setState(() {
                      _selectedIndex = index;
                    });
                  }
                ),
                Expanded(
                  child: widgetOptions[_selectedIndex]
                ),
              ]
          ),
          ),
        );
      }
    });
  }
}
