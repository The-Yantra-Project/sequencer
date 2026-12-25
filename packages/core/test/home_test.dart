import 'package:sequencer_core/sequencer_core.dart';
import 'package:test/test.dart';

int at(int day, int hour) => day * slotsPerDay + hour * 2;

void main() {
  final rules = SlotRules(
    compileSlots(const [
      TimeSlot(
        name: 'Sleep',
        startMin: 23 * 60,
        endMin: 7 * 60,
        days: {1, 2, 3, 4, 5, 6, 7},
        rule: SlotRule.blocked,
        severity: Severity.hard,
      ),
    ]),
    firstWeekday: 1,
  );
  const gym = Task(kind: 3, slots: 2, priority: 0, dueDay: 0, place: 1);
  const homeTask = Task(kind: 1, slots: 2, priority: 0, dueDay: 0, place: 0);

  test('the day starts after the sleep block', () {
    expect(rules.dayStartSlot(0), at(0, 7));
  });

  group('the first item of a day', () {
    test('leaves time to travel from home when it is elsewhere', () {
      final starts = candidateStarts(gym, World(), rules: rules, homePlace: 0);
      final need = const TravelTimes().slots(0, 1, 0);
      expect(need, greaterThan(0));
      expect(starts.first, at(0, 7) + need);
    });

    test('may start right at the day start when it is at home', () {
      expect(
        candidateStarts(homeTask, World(), rules: rules, homePlace: 0).first,
        at(0, 7),
      );
    });

    test('is not held back once something earlier that day is in the way', () {
      final world = World()..occupy(at(0, 9), 2, meeting, 1);
      final starts = candidateStarts(gym, world, rules: rules, homePlace: 0);
      expect(starts, contains(at(0, 11)));
    });

    test('without a home place nothing changes', () {
      expect(candidateStarts(gym, World(), rules: rules).first, at(0, 7));
    });
  });

  group('the trip from home', () {
    Proposal planOf(Item item) => schedule(
      items: [item],
      fixed: World(),
      chooser: const EarliestFitChooser(),
      options: Options(rules: rules, homePlace: 0),
    );

    test('is planned before the first item and ends where it starts', () {
      final proposal = planOf(const Item(id: 'g', task: gym));
      final blocks = planTravel(
        proposal,
        const TravelTimes(),
        homePlace: 0,
        rules: rules,
      );
      expect(blocks, hasLength(1));
      final b = blocks.single;
      expect((b.fromId, b.toId), (homeId, 'g'));
      expect(b.chunk.end, proposal.items.single.placed.first.start);
      expect(b.infeasible, isFalse);
    });

    test('is not planned for an item at home', () {
      final proposal = planOf(const Item(id: 'h', task: homeTask));
      expect(
        planTravel(proposal, const TravelTimes(), homePlace: 0, rules: rules),
        isEmpty,
      );
    });

    test('is infeasible when a fixed event leaves no time to get there', () {
      final world = World()..occupy(at(0, 7), 2, meeting, 1);
      final proposal = schedule(
        items: const [],
        fixed: world,
        chooser: const EarliestFitChooser(),
        options: Options(rules: rules, homePlace: 0),
      );
      final blocks = planTravel(
        proposal,
        const TravelTimes(),
        homePlace: 0,
        rules: rules,
      );
      expect(blocks.single.infeasible, isTrue);
    });

    test('is one per day, and only for the first item', () {
      final world = World()
        ..occupy(at(0, 9), 2, meeting, 1)
        ..occupy(at(0, 12), 2, meeting, 1)
        ..occupy(at(2, 10), 2, meeting, 1);
      final proposal = schedule(
        items: const [],
        fixed: world,
        chooser: const EarliestFitChooser(),
        options: Options(rules: rules, homePlace: 0),
      );
      final blocks = planTravel(
        proposal,
        const TravelTimes(),
        homePlace: 0,
        rules: rules,
      );
      final fromHome = blocks.where((b) => b.fromId == homeId).toList();
      expect(fromHome.map((b) => b.chunk.start ~/ slotsPerDay), [0, 2]);
    });
  });

  test('a fifth place no longer breaks the estimates', () {
    expect(const TravelTimes().slots(0, 4, 0), 2);
  });
}
