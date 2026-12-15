import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

class App extends StatelessComponent {
  const App({super.key});

  @override
  Component build(BuildContext context) {
    return main_([
      header([
        h1([.text("Eve's workshop")]),
      ]),
    ]);
  }
}
