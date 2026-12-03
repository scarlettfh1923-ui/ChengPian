import 'package:chengpian/models/compose_options.dart';
import 'package:chengpian/models/draft.dart';

/// 预置若干中文短文，让首页和稿库打开即有作品感。不是占位拉丁文。
List<Draft> buildSeedDrafts(DateTime now) {
  final yesterday = now.subtract(const Duration(days: 1, hours: 3));
  final twoDays = now.subtract(const Duration(days: 2, hours: 5));
  final fourDays = now.subtract(const Duration(days: 4, hours: 2));
  final todayMorning = DateTime(now.year, now.month, now.day, 8, 40);

  return [
    Draft(
      id: 'seed-luoye',
      title: '落叶还没收干净',
      createdAt: yesterday.subtract(const Duration(hours: 2)),
      updatedAt: yesterday,
      status: DraftStatus.completed,
      options: const ComposeOptions(style: ArticleStyle.essay, tone: VoiceTone.colloquial),
      transcript:
          '我跟你说今天回来物业把落叶堆在拐角了堆得像一座小山，走近了能闻到叶子开始烂的味道，倒也不讨厌，就是很具体。楼上有人练琴，断断续续的，我在单元门口找钥匙听了两句，突然觉得这一天其实没什么大事，可这些声音都在。我没拍照，一拍照就好像一定要留下点什么。上楼的时候我把鞋底那片叶子踢到旁边，很轻，几乎没声音。',
      body: '''小区的物业把落叶堆在拐角，堆得像一座潮湿的小山。我下班回来，走得近了，能闻到叶子开始腐烂的气味，并不讨厌，只是很具体。像有人把秋天堆在那儿，还来不及处理。

楼上有人在练琴，断断续续的，并不完整。我站在单元门口找钥匙的时候听了两句，忽然觉得这一天其实没什么事，可是这些零碎的声音都在。落叶、琴声，还有楼道里那盏老是要过一会儿才亮的灯。

我没有拿出手机拍照。这种时候一拍照，就好像一定要留下点什么。其实不必。走上去的时候，我把鞋底的一片叶子踢到旁边，它很轻，几乎没什么声音。''',
    ),
    Draft(
      id: 'seed-bianlidian',
      title: '便利店的门帘',
      createdAt: twoDays,
      updatedAt: twoDays.add(const Duration(hours: 1)),
      status: DraftStatus.completed,
      options: const ComposeOptions(style: ArticleStyle.observation, tone: VoiceTone.colloquial),
      transcript:
          '凌晨那家24小时便利店的门帘有点脏了，我进去买水，店员在补货，动作很轻，像怕吵醒谁。货架上的关东煮已经关了，只剩下面包和矿泉水还亮着。门口坐着一个打电话的人，声音压得很低，说到一半就笑了一下，又马上收回去。我付完钱出来，街上几乎没车，门帘摆了一下，里面的暖空气跟着漏出来一点，很快就没有了。',
      body: '''凌晨两点，那家通宵便利店的门帘已经有些脏了。我进去买水，店员正在补货，动作很轻，像怕吵醒谁。货架上的关东煮早已关掉，只剩下面包和矿泉水还亮着。

门口蹲着一个打电话的人，声音压得很低。说到一半他笑了一下，又马上把笑收回去，好像这点声音也不该留在街上。

付完钱出来，路上几乎没有车。门帘摆了一下，里面的热气跟着漏出来一点，很快就散了。我站在路边拧开瓶盖，水是常温的，没有预想中那么凉。''',
    ),
    Draft(
      id: 'seed-huiyi',
      title: '关于今天下午的会',
      createdAt: todayMorning,
      updatedAt: todayMorning.add(const Duration(minutes: 50)),
      status: DraftStatus.transcribed,
      options: const ComposeOptions(style: ArticleStyle.commentary, tone: VoiceTone.colloquial),
      transcript:
          '今天下午那个会啊，开了快两个小时，真正要决定的事情其实就一件，要不要把下周的发布再往后推。大家说了很多，什么风险呀资源呀，听着都对，可是谁也不先把那句话说明白。我坐在靠近门的位置，看窗外的树被风吹得不停，突然觉得我们不是在讨论发布时间，是在等一个愿意承担责任的人开口。会结束的时候，结论还是再看看。再看看这三个字，我已经听了好多回了。我回来路上就想，这事要不要写成一段评论，不是为了怼谁，就是把这种推来推去的感觉写清楚。',
      body: '',
    ),
    Draft(
      id: 'seed-yuting',
      title: '雨停在四点',
      createdAt: fourDays,
      updatedAt: fourDays.add(const Duration(hours: 3)),
      status: DraftStatus.completed,
      options: const ComposeOptions(style: ArticleStyle.diary, tone: VoiceTone.colloquial, keepFirstPerson: true),
      transcript:
          '今天下午四点雨忽然停了，我把窗打开一条缝，能闻到土和树叶的味道。桌上的杯子还是早上倒的茶，已经凉了，我还是喝了一口。没有写什么正经的东西，就记一下，怕过两天就忘了这场雨是什么时候停的。晚上打算早点睡。',
      body: '''下午四点，雨忽然停了。我把窗打开一条缝，土和树叶的气味进来，很淡，但一下子就把房间里那点闷气推开了。

桌上的杯子还是早上倒的茶，已经凉了。我还是喝了一口。没有写什么正经的东西，只是想记下：这场雨是四点停的。再过两天，大概就会记成「下过一场雨」，而说不出具体的时刻。

晚上打算早点睡。''',
    ),
  ];
}
