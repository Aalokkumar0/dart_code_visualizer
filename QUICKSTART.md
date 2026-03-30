# Quick Start Guide - Dart Code Visualizer

Get up and running with the Dart Code Visualizer in under 5 minutes!

## 🚀 Installation (2 minutes)

### Prerequisites
- Flutter SDK 3.41+ ([Install Guide](https://docs.flutter.dev/get-started/install))
- A modern web browser (Chrome recommended)

### Setup Steps

```bash
# 1. Navigate to project
cd dart_code_visualizer

# 2. Install dependencies
flutter pub get

# 3. Run the app
flutter run -d chrome
```

That's it! The app will open in Chrome automatically.

## 📖 Basic Usage (3 minutes)

### Your First Visualization

1. **Select a Template**
   - Click the dropdown in the code editor toolbar
   - Choose "Basic" to start simple

2. **Run the Code**
   - Click the green "Run" button
   - Watch as the code executes step-by-step

3. **Explore the Visualization**
   - **Call Stack**: See `main()` function appear
   - **Variables**: Watch variables being created
   - **Event Loop**: Empty for basic code (normal!)
   - **Memory**: Variables stored here

4. **Control Playback**
   - Click **Play** (▶) to auto-advance
   - Click **Pause** (⏸) to stop
   - Use **Next** (⏭) to step forward manually
   - Use **Previous** (⏮) to go back

5. **Try the Timeline**
   - Drag the slider at the bottom
   - See how execution changes over time
   - This is "time-travel debugging"!

### Advanced Example: Async/Await

1. Select "Async/Await" template
2. Click Run
3. Notice:
   - Microtasks appear in Event Loop
   - Await creates pauses in execution
   - Call stack shows multiple functions

**What you'll learn:**
- How async operations work in Dart
- Event loop priority (microtasks first!)
- Function call hierarchy

## 🎯 Key Features Quick Reference

### Breakpoints
- **Set**: Click any line number
- **Remove**: Click again
- **Effect**: Playback pauses at that line

### Learning Mode
- Toggle switch in right panel or debugger controls
- Shows detailed explanations for each step
- Perfect for beginners!

### Speed Control
- Buttons: 0.5x | 1x | 2x
- Slower = better understanding
- Faster = quicker review

### Panel Management
- Collapse panels by clicking edge buttons
- Resize by dragging borders
- Toggle visibility in right panel

## 💡 Pro Tips

### Tip 1: Start Simple
Begin with the "Basic" template, then progress to more complex examples.

### Tip 2: Use Learning Mode
Enable it for your first few runs - the explanations are invaluable!

### Tip 3: Set Strategic Breakpoints
Place breakpoints at:
- Variable declarations
- Function calls
- Inside loops

### Tip 4: Watch the Event Loop
The color coding tells you everything:
- **Purple** = Microtasks (high priority)
- **Blue** = Regular events
- **Orange** = Timers

### Tip 5: Time Travel
Use the timeline slider to:
- Review what happened
- See state at specific moments
- Understand execution flow

## 🐛 Troubleshooting

### App won't start?
```bash
# Clear and rebuild
flutter clean
flutter pub get
flutter run -d chrome
```

### Code not executing?
- Check for syntax errors in your code
- Make sure there's a `main()` function
- Try a built-in template first

### Panels not showing?
- Check toggles in right panel
- Try collapsing/expanding panels
- Refresh the browser

### Build fails?
```bash
# Update Flutter
flutter upgrade

# Then rebuild
flutter build web
```

## 📚 Next Steps

Once you're comfortable with the basics:

1. **Try All Templates**
   - Basic → Async/Await → Futures → Streams → Classes → Event Loop

2. **Paste Your Own Code**
   - Start with small snippets
   - Gradually increase complexity
   - See how YOUR code executes!

3. **Experiment**
   - Create infinite loops (then break them!)
   - Nest functions deeply
   - Mix sync and async code
   - Create multiple objects

4. **Read the Docs**
   - [README.md](README.md) - Full documentation
   - [EXAMPLES.md](EXAMPLES.md) - Code examples with explanations
   - [BUG_FIXES.md](BUG_FIXES.md) - Known issues and fixes

## 🎓 Using for Learning

### For Students
1. Paste homework assignments
2. Step through execution
3. Understand WHAT happens
4. Learn WHY it happens
5. Debug your own code

### For Teachers
1. Prepare example code
2. Show live execution in class
3. Explain concepts visually
4. Let students experiment
5. Assign visualization exercises

### For Professionals
1. Test algorithm implementations
2. Understand library code
3. Debug tricky async issues
4. Document behavior
5. Share with team

## ⌨️ Keyboard Shortcuts

| Key | Action |
|-----|--------|
| Space | Play/Pause |
| ← | Previous step |
| → | Next step |
| Home | Go to start |
| End | Go to end |
| L | Toggle learning mode |

*Note: Some shortcuts may require focus on specific elements*

## 🌟 Example Learning Path

**Day 1**: Variables and Types
- Use "Basic" template
- Focus on Variables panel
- Learn type indicators

**Day 2**: Functions
- Use "Classes" template  
- Watch call stack grow
- Understand parameters

**Day 3**: Async Basics
- Use "Futures" template
- Study event loop
- Learn microtask priority

**Day 4**: Advanced Async
- Use "Async/Await" template
- Compare with Futures
- Understand await behavior

**Day 5**: Complex Patterns
- Use "Event Loop" template
- Mix all concepts
- Create your own examples

## 🆘 Getting Help

1. **Check Documentation**
   - Most questions answered in README.md

2. **View Examples**
   - EXAMPLES.md has 8 detailed examples

3. **Report Issues**
   - Use GitHub Issues (if available)
   - Include code snippet
   - Describe expected vs actual behavior

## ✅ Success Checklist

You've mastered the basics when you can:

- [ ] Run code and see visualization
- [ ] Navigate steps manually
- [ ] Use auto-play feature
- [ ] Set and use breakpoints
- [ ] Explain what call stack shows
- [ ] Explain what event loop shows
- [ ] Track variable changes
- [ ] Use timeline slider effectively
- [ ] Toggle learning mode
- [ ] Adjust playback speed

## 🎉 You're Ready!

You now have everything you need to visualize and understand Dart code execution. Happy learning!

---

**Remember**: The best way to learn is by experimenting. Try breaking things, then figure out why they broke using the visualizer!

*Built with ❤️ for the Dart community*
