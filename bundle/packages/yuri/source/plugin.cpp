#include <QQmlExtensionPlugin>
#include <qqml.h>

#include <QQuickItem>
#include <QQuickWindow>
#include <QPainterPath>
#include <QPointer>
#include <QRegion>
#include <QTimer>
#include <QEvent>
#include <QDebug>

#include <KWindowEffects>

class BlurRegion : public QQuickItem
{
    Q_OBJECT

    Q_PROPERTY(bool blurAvailable READ blurAvailable
               NOTIFY blurAvailableChanged)

public:
    explicit BlurRegion(QQuickItem *parent = nullptr)
        : QQuickItem(parent)
    {
        connect(this, &QQuickItem::windowChanged,
                this, &BlurRegion::attachWindow);
    }

    bool blurAvailable() const
    {
        return m_available;
    }

signals:
    void blurAvailableChanged();

protected:
    bool eventFilter(QObject *object, QEvent *event) override
    {
        if (object == m_window.data()) {
            switch (event->type()) {
            case QEvent::Show:
            case QEvent::Expose:
            case QEvent::Resize:
            case QEvent::PlatformSurface:
                scheduleUpdate();
                break;
            default:
                break;
            }
        }

        return false;
    }

private:
    QPointer<QQuickWindow> m_window;
    bool m_pending = false;
    bool m_available = false;

    void attachWindow(QQuickWindow *window)
    {
        if (m_window) {
            m_window->removeEventFilter(this);
            disconnect(m_window.data(), nullptr,
                       this, nullptr);
        }

        m_window = window;

        if (!window)
            return;

        window->installEventFilter(this);

        connect(window, &QWindow::visibleChanged,
                this, [this](bool visible) {
            if (visible)
                scheduleUpdate();
        });

        scheduleUpdate();
    }

    void scheduleUpdate()
    {
        if (m_pending)
            return;

        m_pending = true;

        QTimer::singleShot(0, this, [this] {
            m_pending = false;
            updateBlur();
        });
    }

    void updateBlur()
    {
        auto *window = m_window.data();

        if (!window || !window->isVisible()
            || !window->isExposed()
            || window->width() <= 0
            || window->height() <= 0)
            return;

        bool available = KWindowEffects::isEffectAvailable(
            KWindowEffects::BlurBehind);

        if (m_available != available) {
            m_available = available;
            emit blurAvailableChanged();
        }

        if (!available)
            return;

        QPainterPath shape;

        shape.addRoundedRect(
            QRectF(0, 0, window->width(),
                   window->height()),
            10, 10);

        const QRegion region(
            shape.toFillPolygon().toPolygon());

        KWindowEffects::enableBlurBehind(
            window, true, region);
    }
};

class YuriAcrylicPlugin : public QQmlExtensionPlugin
{
    Q_OBJECT
    Q_PLUGIN_METADATA(IID QQmlExtensionInterface_iid)

public:
    void registerTypes(const char *uri) override
    {
        qmlRegisterType<BlurRegion>(
            uri, 1, 0, "BlurRegion");

        qInfo() << "Violet: Yuri Acrylic module loaded";
    }
};

#include "plugin.moc"
