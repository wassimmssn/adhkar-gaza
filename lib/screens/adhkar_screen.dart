import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../l10n/app_strings.dart';
import '../providers/adhkar_provider.dart';
import '../providers/settings_provider.dart';
import '../widgets/glass_widgets.dart';
import 'adhkar/completion_view.dart';
import 'adhkar/dhikr_view.dart';

class AdhkarScreen extends StatelessWidget {
  final String title;

  const AdhkarScreen({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Consumer<AdhkarProvider>(
      builder: (context, provider, _) => Scaffold(
        extendBody: true,
        extendBodyBehindAppBar: true,
        appBar: _buildAppBar(context, provider),
        body: _buildBody(context, provider),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context, AdhkarProvider provider) {
    final lang = Provider.of<SettingsProvider>(context, listen: false).language;
    return GlassAppBar(
      title: title,
      scrollOffset: 50,
      actions: [
        if (provider.canUndo && !provider.isCompleted)
          IconButton(
            icon: const Icon(Icons.undo_rounded),
            tooltip: AppStrings.get('undo', lang),
            onPressed: () {
              provider.undo();
              try {
                HapticFeedback.mediumImpact();
              } catch (_) {}
            },
          ),
      ],
    );
  }

  Widget _buildBody(BuildContext context, AdhkarProvider provider) {
    if (provider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (provider.adhkarList.isEmpty) {
      final lang = Provider.of<SettingsProvider>(context, listen: false).language;
      return Center(
        child: Text(
          AppStrings.get('no_adhkar_found', lang),
          style: Theme.of(context).textTheme.headlineMedium,
        ),
      );
    }
    return provider.isCompleted
        ? CompletionView(provider: provider)
        : DhikrView(provider: provider);
  }
}
