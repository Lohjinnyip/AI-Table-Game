#!/system/bin/sh
# Puts the game's icon back on the table's home screen (uninstalling an app removes it there). Pushed and run by
# table_common.ps1 (Install-OnTable). Usage on the table: sh home_icon.sh <package>
PKG="$1"
D=/data/data/com.android.launcher3/databases/launcher_3_by_4.db
if ! command -v sqlite3 >/dev/null 2>&1 || [ ! -w "$D" ]; then
  echo "icon: can't change the home screen from here - open Apps and drag 'AI table game' onto it"
  exit 0
fi
if [ -n "$(sqlite3 $D "select _id from favorites where intent like '%component=$PKG/%';")" ]; then
  echo "icon: already on the home screen"
  exit 0
fi
am force-stop com.android.launcher3
ID=$(sqlite3 $D 'select ifnull(max(_id),0)+1 from favorites;')
sqlite3 $D "insert into favorites (_id,title,intent,container,screen,cellX,cellY,spanX,spanY,itemType,profileId,rank,restored,options,modified) values ($ID,'AI table game','#Intent;action=android.intent.action.MAIN;category=android.intent.category.LAUNCHER;launchFlags=0x10200000;component=$PKG/com.godot.game.GodotAppLauncher;end',-100,0,2,4,1,1,0,0,0,0,0,$(date +%s)000);"
echo "icon: put back on the home screen"
