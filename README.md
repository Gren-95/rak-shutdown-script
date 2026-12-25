# Classroom Shutdown Script

A small PowerShell window that shuts down the Windows 10 computers in classroom A326 over the network.

![The window: a heading, 17 computer buttons, "Destroy productivity!!!", "COUNTER!!!!" and "Close"](images/window-preview.png)

*Preview drawn from the button positions in the script, with a made-up user name. It is not a screenshot.*

## A note from now

I wrote the first version in 2022, when I did not know what functions were. Every button was its own copied block, and the shutdown command was written out 34 times. The rewrite does the same thing with functions and one loop. The old version is still in the commit history.

## Buttons

| Button | What it does |
| --- | --- |
| `A326-01` to `A326-17` | Shuts down that computer after 60 seconds, with a message |
| Destroy productivity!!! | Asks first, then shuts down all 17 computers |
| COUNTER!!!! | Cancels a shutdown that is waiting on your own computer |
| Close | Closes the window |

## Run it

```powershell
powershell -ExecutionPolicy Bypass -File .\shutdown-classroom-a326.ps1
```

You need administrator rights on the other computers, on the same network. Use it only where you have permission, because people can lose unsaved work.

To use it in another room, change `$Room`, `$ComputerCount` and `$ButtonLabels` at the top of the script.
