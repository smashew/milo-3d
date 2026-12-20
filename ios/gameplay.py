"""Run the shared mechanics against the scenes included in the iOS pack."""
import os, pathlib, subprocess, tempfile
root = pathlib.Path(__file__).resolve().parents[1]
os.chdir(root)
subprocess.run(['bash','ios/build.sh','stage'],check=True)
godot = os.getenv('GODOT',str(root/'.tools/Godot.app/Contents/MacOS/Godot'))
with tempfile.TemporaryDirectory() as temp:
    stage=pathlib.Path(temp)
    import shutil
    for pattern in ('*.gd','*.tscn','*.gdshader','project.godot','icon.svg'):
        for source in pathlib.Path('.tools/ios-game').glob(pattern):
            shutil.copy(source,stage)
    save=stage/'locker.gd'
    save.write_text(save.read_text().replace('user://station-test.cfg','res://test.cfg'))
    for name in ['test','armor_test','fly_test','triple_test','station_test','ios/boss_test','ios/motion_test','ios/mobile_test']:
        (stage/'test.cfg').unlink(missing_ok=True)
        code=pathlib.Path(name+'.gd').read_text()
        if name=='test':
            code=code.replace('flight.tscn','race.tscn')
        # Accelerated fights queue many simultaneous half-second audio clips.
        # Stop advancing combat and drain playback before shutting down Godot.
        code=code.replace('\n\tquit()', '\n\tfor scene in root.get_children(): scene.set_process(false)\n\tawait create_timer(1.2).timeout\n\tquit()')
        script=stage/'check.gd'
        script.write_text(code.replace('func _initialize():','func _initialize():\n\tcreate_timer(14).timeout.connect(func(): quit(1))'))
        command=[godot,'--verbose','--headless','--path',temp,'--script',str(script)]
        if name=='ios/mobile_test': command+=['--','--touch-test']
        result=subprocess.run(command,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True,timeout=25)
        print(name, flush=True)
        for line in result.stdout.splitlines():
            if any(word in line for word in ('PASS','WARNING','ERROR','Leaked instance','at: run')):
                print(line,flush=True)
        if result.returncode or 'PASS' not in result.stdout or 'ERROR:' in result.stdout:
            raise SystemExit(1)
