# Connect Focus Timer to Statistics Dynamically

## Current Progress
✅ Created TODO.md and planned steps

## Steps:
- [✅] Step 1: Enhance StatsViewModel (add total all-time focus, daily grouping, notify method)

- [✅] Step 2: Update main.dart (add app-wide ChangeNotifierProvider<StatsViewModel>)

- [✅] Step 3: Modify FocusTimerScreen (call viewmodel notify after session add, handle pause save)

- [✅] Step 4: Update StatsScreen (use formattedTotalFocusAllTime)

- [✅] Step 5: Test (run app, verify updates)
- [✅] Step 6: Complete


## Notes
- Keep existing weekly focus, add all-time total
- Save on complete and pause
- Real-time UI updates via notifyListeners()
- No persistence needed
- UI design unchanged
