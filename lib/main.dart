import 'package:material_ui/material_ui.dart';

import 'game.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(
          title: const Align(
            alignment: Alignment.centerLeft,
            child: Text('Birdle'),
          ),
        ),
        body: const Center(child: GamePage()),
      ),
    );
  }
}

class Tile extends StatelessWidget {
  const Tile(this.letter, this.hitType, {super.key});

  final String letter;
  final HitType hitType;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: Duration(milliseconds: 500),
      curve: Curves.bounceIn,
      width: 60.0,
      height: 60.0,
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        color: switch (hitType) {
          HitType.hit => Colors.green,
          HitType.partial => Colors.yellow,
          HitType.miss => Colors.grey,
          _ => Colors.white,
        },
      ),
      child: Center(
        // 居中显示字母
        child: Text(
          letter.toUpperCase(),
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ),
    );
  }
}

// 将GamePage从无状态组件转化为有状态组件，执行以下步骤：
// 1.将继承从Statelesswidget改为 StatefulWidget
// 2.创建一个名为 _GamePageSate 的新类，它将持有可变状态和build方法，并将所有的实例化属性迁移到状态对象中
// 3.GamePage中实现createState方法，并使用该方法返回_GamePageState
class GamePage extends StatefulWidget {
  const GamePage({super.key});

  @override
  State<GamePage> createState() => _GamePageState();
}

// 创建 _GamePageSate类，它将持有可变状态和build方法，将 build 方法以及所有在 widget 上实例化的属性 从 GamePage 移到状态对象中。
class _GamePageState extends State<GamePage> {
  final Game _game = Game();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0), // 边缘
      child: Column(
        children: [
          for (var guess in _game.guesses)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var letter in guess)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 2.5,
                      vertical: 2.5,
                    ),
                    child: Tile(letter.char, letter.type),
                  ),
              ],
            ),
          GuessInput(
            // 当每次需要修改State对象的时候，都必须调用SetState来通知框架更新用户界面，并再次调用build方法
            // 在这个应用中，当用户进行了guess，他们的guess会被放在Game对象上，是GamePage的一个属性，因此它的状态可能改变，且需要UI更新，当这个抓过你太呗修改了，那么就需要重新绘制网格，来显示用户的猜测
            // 为了实现这个功能，请更新回调函数 传递给 GuessInput，这个函数需要调用setState，setState需要去执行确定用户是否猜测正确的逻辑。
            // 这里的游戏逻辑被抽象到了game.dart
            onSubmitGuess: (String guess) {
              if (guess.length != 5 || !_game.isLegalGuess(guess)) {
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(const SnackBar(content: Text('请输入词库中的 5 字母单词')));
                return;
              }

              setState(() {
                // 传递一个函数
                _game.guess(guess);
              });
            },
          ),
        ],
      ),
    );
  }
}

// 将guessInput改为状态组件
class GuessInput extends StatefulWidget {
  const GuessInput({super.key, required this.onSubmitGuess});

  final void Function(String) onSubmitGuess;

  @override
  State<GuessInput> createState() => _GuessInputState();
}

// 创建一个配套的状态类
class _GuessInputState extends State<GuessInput> {
  final TextEditingController _textEditingController = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  // 实现dispose()创建状态
  @override
  void dispose() {
    _textEditingController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  //
  void _onSubmit() {
    widget.onSubmitGuess(_textEditingController.text.trim());
    _textEditingController.clear();
    _focusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              maxLength: 5,
              focusNode: _focusNode,
              autofocus: true,
              decoration: const InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(35)),
                ),
              ),
              controller: _textEditingController,
              onSubmitted: (input) {
                _onSubmit();
              },
            ),
          ),
        ),
        IconButton(
          padding: EdgeInsets.zero,
          icon: const Icon(Icons.arrow_circle_up),
          onPressed: _onSubmit,
        ),
      ],
    );
  }
}
