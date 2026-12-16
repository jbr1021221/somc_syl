// From the project root run: java -Djava.awt.headless=true tools/icon/Launcher.java
// Crest source: https://en.wikipedia.org/wiki/File:MAG_Osmani_Medical_College_logo.png
import java.awt.*;
import java.awt.image.BufferedImage;
import java.io.File;
import javax.imageio.ImageIO;

class Launcher {
    static BufferedImage crest;

    static BufferedImage render(int size, boolean adaptive) {
        int n = size * 4;
        BufferedImage canvas = new BufferedImage(n, n, BufferedImage.TYPE_INT_ARGB);
        Graphics2D g = canvas.createGraphics();
        g.setRenderingHint(RenderingHints.KEY_ANTIALIASING, RenderingHints.VALUE_ANTIALIAS_ON);
        g.setRenderingHint(RenderingHints.KEY_INTERPOLATION, RenderingHints.VALUE_INTERPOLATION_BICUBIC);
        double scale = n / (adaptive ? 1080.0 : 720.0);
        g.scale(scale, scale);
        if (adaptive) {
            // Leave room for circular launcher masks.
            g.translate(540, 540);
            g.scale(0.93, 0.93);
            g.translate(-540, -540);
        }
        if (!adaptive) {
            g.setPaint(new GradientPaint(0, 0, new Color(0x1675D1), 0, 720, new Color(0x102C75)));
            g.fillRoundRect(0, 0, 720, 720, 310, 310);
            g.translate(-180, -180);
        }
        // Calendar cover, paper, and two binding loops in Android's 108 dp viewport.
        g.setColor(new Color(0x091F5B));
        g.fillRoundRect(268, 296, 544, 540, 142, 142);
        g.setColor(new Color(0xB8D8F8));
        g.fillRoundRect(268, 285, 544, 536, 142, 142);
        g.setColor(Color.WHITE);
        g.fillRoundRect(268, 280, 544, 526, 142, 142);
        g.setPaint(new GradientPaint(268, 280, new Color(0x22D5BE), 812, 380, new Color(0x03A89C)));
        g.fillRoundRect(268, 280, 544, 172, 142, 142);
        g.setColor(Color.WHITE);
        g.fillRect(268, 380, 544, 80);
        for (int x : new int[]{400, 680}) {
            g.setColor(new Color(0x0C4775));
            g.fillRoundRect(x-32, 279, 64, 78, 64, 64);
            g.setColor(Color.WHITE);
            g.fillRoundRect(x-23, 239, 46, 102, 46, 46);
        }
        g.drawImage(crest, 310, 371, 460, 431, null);
        g.dispose();
        BufferedImage icon = new BufferedImage(size, size, BufferedImage.TYPE_INT_ARGB);
        g = icon.createGraphics();
        g.drawImage(canvas.getScaledInstance(size, size, Image.SCALE_AREA_AVERAGING), 0, 0, null);
        g.dispose();
        return icon;
    }

    public static void main(String[] args) throws Exception {
        crest = ImageIO.read(new File("tools/icon/crest.png"));
        int[] sizes = {48, 72, 96, 144, 192};
        int i = 0;
        for (String density : new String[]{"mdpi", "hdpi", "xhdpi", "xxhdpi", "xxxhdpi"}) {
            File dir = new File("android/app/src/main/res/mipmap-" + density);
            int size = sizes[i++];
            ImageIO.write(render(size, false), "png", new File(dir, "ic_launcher.png"));
            ImageIO.write(render(size * 108 / 48, true), "png", new File(dir, "launcher_foreground.png"));
        }
    }
}
