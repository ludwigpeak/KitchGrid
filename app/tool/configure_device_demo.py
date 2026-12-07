"""Opt-in ADB demo configuration. Backs up app DB, merges IDs, atomically replaces.

Run in a normal local terminal if the agent executor blocks ADB's loopback port.
Only the explicitly named debug app is accessed; never clears app data.
"""
from pathlib import Path
from datetime import datetime
import argparse
import copy
import hashlib
import json
import os
import shutil
import sqlite3
import subprocess
import sys
import time
import uuid

PACKAGE = 'com.KitchGrid.app'
DB = 'recetas.db'
COLLECTIONS = ['products','recipes','expenses','employees','sales','quotes','events']

def merge(current, demo):
    result = copy.deepcopy(current if current else demo)
    if current:
        if result.get('schema') != 1:
            raise ValueError('Esquema no compatible; no se modificó la app.')
        for key in COLLECTIONS:
            existing = {r['id'] for r in result[key]}
            result[key].extend(copy.deepcopy(r) for r in demo[key] if r['id'] not in existing)
        name = result['settings'].get('name','')
        result['settings']['name'] = (name+' · DEMO KitchGrid') if name and 'DEMO' not in name else (name or demo['settings']['name'])
        month = result['settings']['month']
        for row in result['expenses']:
            if row['id'].startswith('demo-kitchgrid-'): row['month'] = month
        for row in result['sales']:
            if row['id'].startswith('demo-kitchgrid-'): row['date'] = month+'-07'
        result['settings']['completeExpenses'] = False
        if str(result['settings'].get('goal','0')) in {'0','0.00',''}:
            result['settings']['goal'] = demo['settings']['goal']
    result['events'].append({'id':'demo-import-'+uuid.uuid4().hex,
        'date':datetime.now().isoformat(),'action':'Cargar DEMO FICTICIA basada en estructura KitchGrid'})
    result['demo'] = copy.deepcopy(demo['demo'])
    return result

def locate_adb():
    for p in [shutil.which('adb'),
        str(Path(os.environ.get('USERPROFILE',''))/'dev/android-sdk/platform-tools/adb.exe'),
        str(Path(os.environ.get('LOCALAPPDATA',''))/'Android/Sdk/platform-tools/adb.exe')]:
        if p and Path(p).is_file(): return p
    raise RuntimeError('No se encontró adb. Indica --adb con su ruta.')

def locate_dart():
    p = shutil.which('dart')
    if p:
        exe=Path(p).parent/'cache/dart-sdk/bin/dart.exe'
        if exe.is_file(): return str(exe)
        if Path(p).suffix.lower() != '.bat': return p
    p=Path(__file__).resolve().parents[3]/'.tooling/flutter/bin/cache/dart-sdk/bin/dart.exe'
    if p.is_file(): return str(p)
    raise RuntimeError('No se encontró Dart. Indica --dart con la ruta a dart.exe.')

def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--adb');parser.add_argument('--dart');parser.add_argument('--serial')
    parser.add_argument('--payload',type=Path)
    args=parser.parse_args()
    here=Path(__file__).resolve().parent
    candidates=[here/'kitchgrid-demo.json',here.parent/'kitchgrid-demo.json',here.parents[1]/'demo/kitchgrid-demo.json']
    payload=args.payload or next((p for p in candidates if p.is_file()),candidates[0])
    demo=json.loads(payload.read_text(encoding='utf-8'))
    if demo.get('demo',{}).get('fictional') is not True: raise ValueError('Solo se admite la demo ficticia identificada.')
    dart=args.dart or locate_dart()
    def validate(path):
        r=subprocess.run([dart,str(here/'validate_demo.dart'),str(path)],capture_output=True,text=True)
        if r.returncode: raise RuntimeError('Datos inválidos: '+r.stderr+r.stdout)
    validate(payload)
    adb=args.adb or locate_adb()
    def run(cmd, data=None, check=True):
        p=subprocess.run([adb,*cmd],input=data,stdout=subprocess.PIPE,stderr=subprocess.PIPE)
        if check and p.returncode: raise RuntimeError(p.stderr.decode('utf-8','replace') or p.stdout.decode('utf-8','replace'))
        return p
    devices=run(['devices']).stdout.decode().splitlines()[1:]
    connected=[line.split()[0] for line in devices if len(line.split())>=2 and line.split()[1]=='device']
    if args.serial:
        if args.serial not in connected: raise RuntimeError('La tableta indicada no está autorizada/conectada.')
        serial=args.serial
    else:
        if len(connected)!=1: raise RuntimeError('Debe haber una sola tableta autorizada, o indicar --serial.')
        serial=connected[0]
    def device(cmd, **kwargs): return run(['-s',serial,*cmd],**kwargs)
    def app(cmd, **kwargs): return device(['exec-out','run-as',PACKAGE,*cmd],**kwargs)
    device(['shell','pm','path',PACKAGE])
    private=app(['pwd']).stdout.decode().strip()
    if not private.endswith('/'+PACKAGE): raise RuntimeError('No se verificó el directorio privado de KitchGrid.')
    device(['shell','am','force-stop',PACKAGE])
    listed=app(['ls','databases'],check=False)
    if listed.returncode or DB not in listed.stdout.decode().split():
        device(['shell','am','start','-n',PACKAGE+'/.MainActivity'])
        time.sleep(2)
        device(['shell','am','force-stop',PACKAGE])
        listed=app(['ls','databases'])
    names=listed.stdout.decode().split()
    if DB not in names: raise RuntimeError('Abre KitchGrid una vez para crear la base. No se borró ningún dato.')
    folder=payload.parent/'backups'/datetime.now().strftime('%Y%m%d-%H%M%S-%f')
    original=folder/'original';working=folder/'working'
    original.mkdir(parents=True);working.mkdir()
    for name in [DB,DB+'-wal',DB+'-shm',DB+'-journal']:
        if name in names:
            raw=app(['cat','databases/'+name]).stdout
            (original/name).write_bytes(raw);(working/name).write_bytes(raw)
    local=working/DB
    with sqlite3.connect(local) as con:
        if con.execute('PRAGMA integrity_check').fetchone()[0]!='ok': raise RuntimeError('Base no íntegra: se conserva respaldo, no se carga.')
        row=con.execute('SELECT revision,body FROM app_state WHERE id=1').fetchone()
        current=json.loads(row[1]) if row else None
        if row and current['revision']!=row[0]: raise RuntimeError('Revisión inconsistente; no se carga.')
        merged=merge(current,demo)
        merged['revision']=(row[0] if row else 0)+1
        merged_path=folder/'merged.json'
        merged_path.write_text(json.dumps(merged,ensure_ascii=False),encoding='utf-8')
        validate(merged_path)
        con.execute('INSERT OR REPLACE INTO app_state(id,revision,body) VALUES(1,?,?)',
            (merged['revision'],json.dumps(merged,ensure_ascii=False)))
        con.commit()
        con.execute('PRAGMA wal_checkpoint(TRUNCATE)')
        con.execute('PRAGMA journal_mode=DELETE')
    con.close()
    raw=local.read_bytes()
    # dd writes into the app's private directory; no public staging with payroll data.
    staged='databases/kitchgrid-import.db'
    device(['exec-in','run-as',PACKAGE,'dd','of='+staged,'bs=65536'],data=raw)
    if hashlib.sha256(app(['cat',staged]).stdout).digest()!=hashlib.sha256(raw).digest():
        raise RuntimeError('No coincide la copia temporal; la base original se conserva.')
    promoted=False
    try:
        for suffix in ['-wal','-shm','-journal']:
            app(['rm','-f','databases/'+DB+suffix])
        app(['mv','-f',staged,'databases/'+DB])
        promoted=True
        if hashlib.sha256(app(['cat','databases/'+DB]).stdout).digest()!=hashlib.sha256(raw).digest():
            raise RuntimeError('No coincide la base instalada.')
    except Exception:
        # Restore all captured originals; never clear app data.
        device(['exec-in','run-as',PACKAGE,'dd','of=databases/'+DB,'bs=65536'],data=(original/DB).read_bytes())
        for name in names:
            if name in [DB+'-wal',DB+'-shm',DB+'-journal']:
                device(['exec-in','run-as',PACKAGE,'dd','of=databases/'+name,'bs=65536'],data=(original/name).read_bytes())
        raise
    finally:
        if promoted: device(['shell','am','start','-n',PACKAGE+'/.MainActivity'])
    print('DEMO cargada y base verificada. Se conservaron los registros anteriores.')
    print('Respaldo privado local:',original)
    print('La prueba visual en tableta debe confirmar que KitchGrid abre sin errores.')

if __name__=='__main__':
    try: main()
    except Exception as exc:
        print('NO SE CONFIRMA CARGA:',exc,file=sys.stderr)
        sys.exit(1)
