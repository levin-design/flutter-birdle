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
        body: Center(child: GamePage()),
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
    return Container(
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
      isAntiAlias: true,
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
  GamePage({super.key});

  final Game _game = Game();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0), // 边缘
      child: Column(
        spacing: 5.0, // 竖轴间距
        children: [
          for (final guess in _game.guesses)
            Row(
              spacing: 5.0, // 横轴间距
              children: [
                for (final letter in guess) Tile(letter.char, letter.type),
              ],
            ),
            GuessInput(
              onSubmitGuess: (guess){
                print(guess);
              },
            )
        ],
      ),
    );
  }
}

class GuessInput extends StatelessWidget {
  GuessInput({super.key, required this.onSubmitGuess});

  final void Function(String) onSubmitGuess;

  final TextEditingController _textEditingController = TextEditingController();
  
  final FocusNode _focusNode = FocusNode();
  @override
  Widget build(BuildContext context) {
    return Row( // 水平布局
      children: [
        Expanded( // 占满剩余空间
          child: Padding( // 边缘
            padding: const EdgeInsets.all(8.0),
            child: TextField( // 输入框
              maxLength: 5,
              autofocus: true,
              focusNode: _focusNode, // 焦点节点
              decoration: InputDecoration( // 输入框装饰
                hintText: '输入猜词',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(35)), // 圆角
                ),
              ),
              controller: _textEditingController, // 输入框控制器
              onSubmitted: (input){ // 输入框提交事件
                onSubmitGuess(_textEditingController.text.trim());// 提交猜测
                _textEditingController.clear(); // 清空输入框
                _focusNode.requestFocus(); // 请求焦点
              },
            ),
          ),
        ),
        IconButton( 
          iconSize: 50.0,
          padding: EdgeInsets.zero,
          icon: const Icon(Icons.arrow_circle_up),
          onPressed: (){
            onSubmitGuess(_textEditingController.text.trim());// 提交猜测
            _textEditingController.clear(); // 清空输入框
            _focusNode.requestFocus(); // 请求焦点
          },
        ),
      ],
    );
  }
}
