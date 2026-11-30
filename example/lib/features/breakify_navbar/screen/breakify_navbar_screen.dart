import 'package:breakify/breakify.dart';
import 'package:material_ui/material_ui.dart';

const List<({String label, IconData icon, IconData? selectedIcon})>
_destinations = [
  (label: 'Home', icon: Icons.home_outlined, selectedIcon: Icons.home),
  (label: 'Services', icon: Icons.work, selectedIcon: null),
  (label: 'Products', icon: Icons.shopping_bag, selectedIcon: null),
  // (label: 'Solutions', icon: Icons.lightbulb, selectedIcon: null),
  // (label: 'Pricing', icon: Icons.attach_money, selectedIcon: null),
  // (label: 'Resources & Guides', icon: Icons.folder, selectedIcon: null),
  // (label: 'Documentation', icon: Icons.menu_book, selectedIcon: null),
  // (label: 'Customer Support', icon: Icons.support_agent, selectedIcon: null),
  // (label: 'About', icon: Icons.info, selectedIcon: null),
  // (label: 'Contact', icon: Icons.contact_mail, selectedIcon: null),
];

class BreakifyNavbarScreen extends StatefulWidget {
  const BreakifyNavbarScreen({super.key});

  @override
  State<BreakifyNavbarScreen> createState() => _BreakifyNavbarScreenState();
}

class _BreakifyNavbarScreenState extends State<BreakifyNavbarScreen> {
  BreakifyNavbarMenuType _menuType = BreakifyNavbarMenuType.dropdown;
  BreakifyNavbarScrollBehavior _scroll = BreakifyNavbarScrollBehavior.fixed;
  BreakifyNavbarDrawerSide _side = BreakifyNavbarDrawerSide.left;
  BreakifyNavbarPosition _position = BreakifyNavbarPosition.top;
  bool _responsivePosition = true;
  BreakifyNavbarSelectionType _selectionType =
      BreakifyNavbarSelectionType.filled;
  bool _customSelectionColors = false;
  bool _customStyle = false;
  bool _disableLast = false;
  int _selectedIndex = 0;

  BreakifyNavbarItem _item(
    String label,
    IconData icon, {
    IconData? selectedIcon,
    bool enabled = true,
  }) {
    return BreakifyNavbarItem(
      label: label,
      icon: icon,
      selectedIcon: selectedIcon,
      enabled: enabled,
      onTap: () {},
    );
  }

  @override
  Widget build(BuildContext context) {
    final position = _responsivePosition
        ? const BreakifyValue<BreakifyNavbarPosition>(
            sm: BreakifyNavbarPosition.bottom,
            md: BreakifyNavbarPosition.left,
          )
        : _position;

    return Scaffold(
      body: BreakifyNavbar(
        position: position,
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) =>
            setState(() => _selectedIndex = index),
        logo: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              tooltip: 'Back',
              icon: const Icon(Icons.arrow_back),
              onPressed: () => Navigator.maybePop(context),
            ),
            const Text(
              'Breakify',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
          ],
        ),
        items: [
          for (var index = 0; index < _destinations.length; index++)
            _item(
              _destinations[index].label,
              _destinations[index].icon,
              selectedIcon: _destinations[index].selectedIcon,
              enabled: index != _destinations.length - 1 || !_disableLast,
            ),
        ],
        menuType: _menuType,
        drawerSide: _side,
        scrollBehavior: _scroll,
        menuIcon: _customStyle ? Icons.apps : Icons.menu,
        closeIcon: _customStyle ? Icons.cancel : Icons.close,
        backgroundColor: _customStyle ? Colors.indigo.shade900 : null,
        foregroundColor: _customStyle ? Colors.white : null,
        menuBackgroundColor: _customStyle ? Colors.indigo.shade700 : null,
        selection: BreakifyNavbarSelection(
          type: _selectionType,
          color: _customSelectionColors ? Colors.amber : null,
          foregroundColor: _customSelectionColors
              ? Colors.deepOrange.shade900
              : null,
          thickness: 3,
        ),
        height: _customStyle ? 80 : 64,
        itemSpacing: _customStyle ? 24 : 8,
        padding: EdgeInsets.symmetric(horizontal: _customStyle ? 32 : 16),
        body: Builder(
          builder: (context) => ListView(
            padding: MediaQuery.paddingOf(context)
                .add(const EdgeInsets.all(16)),
            children: [
              Card(
                child: ExpansionTile(
                  title: const Text('BreakifyNavbar'),
                  subtitle: Text(
                    'Selected: ${_destinations[_selectedIndex].label}',
                  ),
                  initiallyExpanded: true,
                  children: [
                    _Choice<BreakifyNavbarMenuType>(
                      label: 'Mobile menu',
                      values: BreakifyNavbarMenuType.values,
                      selected: _menuType,
                      onChanged: (v) => setState(() => _menuType = v),
                    ),
                    _Choice<BreakifyNavbarDrawerSide>(
                      label: 'Drawer side',
                      values: BreakifyNavbarDrawerSide.values,
                      selected: _side,
                      onChanged: (v) => setState(() => _side = v),
                    ),
                    _Choice<BreakifyNavbarScrollBehavior>(
                      label: 'Scroll behavior',
                      values: BreakifyNavbarScrollBehavior.values,
                      selected: _scroll,
                      onChanged: (v) => setState(() => _scroll = v),
                    ),
                    _Choice<BreakifyNavbarPosition>(
                      label: 'Position',
                      values: BreakifyNavbarPosition.values,
                      selected: _position,
                      onChanged: (v) => setState(() {
                        _position = v;
                        _responsivePosition = false;
                      }),
                    ),
                    _Choice<BreakifyNavbarSelectionType>(
                      label: 'Selection style',
                      values: BreakifyNavbarSelectionType.values,
                      selected: _selectionType,
                      onChanged: (v) => setState(() => _selectionType = v),
                    ),
                    SwitchListTile(
                      title: const Text('Custom selection colors'),
                      value: _customSelectionColors,
                      onChanged: (v) =>
                          setState(() => _customSelectionColors = v),
                    ),
                    SwitchListTile(
                      title: const Text(
                        'Responsive position (sm: bottom, md+: left)',
                      ),
                      value: _responsivePosition,
                      onChanged: (v) => setState(() => _responsivePosition = v),
                    ),
                    SwitchListTile(
                      title: const Text('Custom colors, icons and spacing'),
                      value: _customStyle,
                      onChanged: (v) => setState(() => _customStyle = v),
                    ),
                    SwitchListTile(
                      title: const Text('Disable "Contact"'),
                      value: _disableLast,
                      onChanged: (v) => setState(() => _disableLast = v),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Top and bottom positions are horizontal; left and right are '
                'vertical. Responsive mode uses bottom navigation at sm, a '
                'compact rail at md, and an extended rail from lg. Fixed side '
                'positions use a mobile menu at sm. Scroll the navbar '
                'to see more options, resize to test positions, and scroll '
                'the page to test its behavior.',
              ),
              const SizedBox(height: 16),
              for (var i = 1; i <= 40; i++)
                Card(
                  child: ListTile(
                    leading: CircleAvatar(child: Text('$i')),
                    title: Text('Content block $i'),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Choice<T extends Enum> extends StatelessWidget {
  const _Choice({
    required this.label,
    required this.values,
    required this.selected,
    required this.onChanged,
  });

  final String label;
  final List<T> values;
  final T selected;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(label),
      subtitle: Wrap(
        spacing: 8,
        children: [
          for (final v in values)
            ChoiceChip(
              label: Text(v.name),
              selected: v == selected,
              onSelected: (_) => onChanged(v),
            ),
        ],
      ),
    );
  }
}
