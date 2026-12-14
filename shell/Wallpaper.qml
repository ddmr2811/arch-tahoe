import QtQuick
import Quickshell

Canvas {
    // The Dock only allocates the bottom strip, using the same normalized waves.
    property real fullHeight: height
    onFullHeightChanged: requestPaint()
    SystemClock { id: clock; precision: SystemClock.Minutes }
    // Only repaint on a change of period, never on a frame timer.
    readonly property int period: {
        if (!Theme.dynamicWallpaper) return Theme.isLight ? 1 : 3
        const h = clock.date.getHours()
        return h < 6 || h >= 21 ? 3 : h < 9 ? 0 : h < 18 ? 1 : 2
    }
    onPeriodChanged: requestPaint()
    onPaint: {
        const c = getContext("2d");
        const colors = period === 0
            ? ["#faf1dd","#ffb5a4","#b285e8","#8be2f8","#4d95cc","#4b52a7","#11254d"]
            : period === 2
            ? ["#31164d","#96559a","#eb7f86","#ffb372","#b15dbb","#454592","#1a193e"]
            : period === 1
            ? ["#c1eaff","#72bdfc","#5089ee","#b4d7ff","#8ce9e7","#307ddd","#31499a"]
            : ["#101930","#1a367e","#3d73de","#7bd8ff","#216faf","#183880","#070e2c"];
        c.reset();
        c.translate(0, height - fullHeight);
        c.scale(width, fullHeight);
        for (let i = 0; i < 6; ++i) {
            const y = i === 0 ? -1 : 0.19 + i * 0.115;
            const g = c.createLinearGradient(0, Math.max(0,y-0.18), 0.25, y+0.65);
            g.addColorStop(0, colors[i]);
            g.addColorStop(1, colors[i+1]);
            c.fillStyle = g;
            c.beginPath();
            c.moveTo(0,y);
            c.bezierCurveTo(0.39,y+0.38,0.64,y-0.56+i*0.06,1,y-0.19);
            c.lineTo(1,1); c.lineTo(0,1); c.closePath(); c.fill();
        }
    }
}
