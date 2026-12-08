import 'package:material_ui/material_ui.dart';
import 'package:milestone/app/controller/controller.dart';
import 'package:milestone/programs/model/program_phase.dart';
import 'package:milestone/programs/view/view_programs.dart';
import 'package:milestone/programs/widget/widget.dart';
import 'package:milestone/utils/utils.dart';

enum _Category { all, knee, thigh, footAndAnkle, shoulders }

class ProgramsPage extends StatefulWidget {
  const ProgramsPage({super.key});

  @override
  State<ProgramsPage> createState() => _ProgramsPageState();
}

class _ProgramsPageState extends State<ProgramsPage> {
  _Category _selectedCategory = _Category.all;
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    final l10n = context.l10n;
    final categories = {
      _Category.all: l10n.programsAll,
      _Category.knee: l10n.programsKnee,
      _Category.thigh: l10n.programsThigh,
      _Category.footAndAnkle: l10n.programsFootAndAnkle,
      _Category.shoulders: l10n.programsShoulders,
    };
    final programs = [
      (
        image: const AssetImage(AppImages.image1),
        title: l10n.programsHamstringTitle,
        description: l10n.programsHamstringDescription,
        category: _Category.thigh,
        duration: l10n.programsWeeks(4, 10),
        phases: l10n.programsPhases(12),
        phaseDetails: <ProgramPhase>[],
      ),
      (
        image: const AssetImage(AppImages.image2),
        title: l10n.programsPlantarTitle,
        description: l10n.programsPlantarDescription,
        category: _Category.footAndAnkle,
        duration: l10n.programsWeeks(4, 10),
        phases: l10n.programsPhases(12),
        phaseDetails: [
          ProgramPhase(
            title: l10n.programsPhaseOne,
            subtitle: l10n.programsWeeksAndSessions('1–2', 6),
          ),
          ProgramPhase(
            title: l10n.programsPhaseTwo,
            subtitle: l10n.programsWeeksAndSessions('3–6', 12),
          ),
          ProgramPhase(
            title: l10n.programsPhaseThree,
            subtitle: l10n.programsWeeksAndSessions('7–12', 8),
          ),
        ],
      ),
    ];
    final query = _query.trim().toLowerCase();
    final filteredPrograms = programs.where(
      (program) =>
          (_selectedCategory == _Category.all || program.category == _selectedCategory) &&
          (program.title.toLowerCase().contains(query) || program.description.toLowerCase().contains(query)),
    );

    return Scaffold(
      backgroundColor: colors.surface,
      //appBar: const CommonAppBar(content: CommonAppBarContent.logo),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.programs, style: context.headline1()),
                  Gaps.gapMd18,
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: categories.entries.map((entry) {
                        final selected = entry.key == _selectedCategory;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(entry.value),
                            selected: selected,
                            showCheckmark: false,
                            selectedColor: colors.secondary,
                            labelStyle: TextStyle(
                              color: selected ? colors.onPrimary : colors.onSurface,
                            ),
                            onSelected: (_) {
                              setState(() => _selectedCategory = entry.key);
                            },
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  Gaps.gapMd16,
                  CommonSearchBar(
                    hintText: l10n.programsSearch,
                    onChanged: (value) => setState(() => _query = value),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 26, 24, 24),
                children: [
                  if (filteredPrograms.isEmpty)
                    Text(l10n.programsNoResults, style: context.bodyDefault())
                  else
                    for (final program in filteredPrograms) ...[
                      ProgramsCard(
                        image: program.image,
                        title: program.title,
                        description: program.description,
                        duration: program.duration,
                        phases: program.phases,
                        onTap: () {
                          Navigator.of(context, rootNavigator: true).push<void>(
                            MaterialPageRoute(
                              builder: (_) => ViewPrograms(
                                title: program.title,
                                description: program.description,
                                image: program.image,
                                duration: program.duration,
                                structure: program.phases,
                                phases: program.phaseDetails,
                              ),
                            ),
                          );
                        },
                      ),
                      Gaps.gapMd16,
                    ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
