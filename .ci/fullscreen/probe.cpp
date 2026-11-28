// SPDX-License-Identifier: GPL-3.0-or-later
#include <QElapsedTimer>
#include <QGuiApplication>
#include <QQmlComponent>
#include <QQmlEngine>
#include <QQuickWindow>
#include <QScreen>
#include <QtTest>

#include <memory>

static bool waitForState(QQuickWindow *window, QWindow::Visibility visibility,
                         const QRect *expectedBounds = nullptr)
{
    QElapsedTimer elapsed;
    elapsed.start();
    QRect previousBounds;
    int stableSamples = 0;
    while (elapsed.elapsed() < 8000) {
        const QRect bounds = window->geometry();
        const bool matches = window->isExposed() && window->visibility() == visibility
            && (!expectedBounds || bounds == *expectedBounds);
        stableSamples = matches && bounds == previousBounds ? stableSamples + 1 : 0;
        if (stableSamples == 15)
            return true;
        previousBounds = bounds;
        QTest::qWait(40);
    }
    qCritical() << "Expected visibility" << visibility << "with"
                << (expectedBounds ? *expectedBounds : QRect()) << "got"
                << window->visibility() << window->geometry() << "exposed" << window->isExposed();
    return false;
}

static bool roundTrip(QQuickWindow *window, QWindow::Visibility initialState)
{
    if (!waitForState(window, initialState))
        return false;

    const QRect initialBounds = window->geometry();
    const QRect screenBounds = window->screen()->geometry();
    if (initialState == QWindow::Windowed && initialBounds.size() == screenBounds.size()) {
        qCritical() << "Windowed fixture should begin smaller than its screen:" << initialBounds;
        return false;
    }

    window->requestActivate();
    if (!QTest::qWaitForWindowActive(window, 5000)) {
        qCritical() << "Mirror never received native focus";
        return false;
    }
    QTest::keyClick(window, Qt::Key_F11);
    if (!waitForState(window, QWindow::FullScreen, &screenBounds))
        return false;

    QTest::keyClick(window, Qt::Key_Escape);
    if (!waitForState(window, initialState, &initialBounds))
        return false;

    qInfo() << "PASS: F11 filled" << screenBounds << "Escape returned to"
            << initialState << initialBounds;
    return true;
}

int main(int argc, char **argv)
{
    QGuiApplication app(argc, argv);
    if (argc != 4 || app.platformName() != QString::fromLocal8Bit(argv[3])) {
        qCritical() << "Wrong native platform:" << app.platformName();
        return 1;
    }
    qInfo() << "Native Qt 6 platform:" << app.platformName() << qVersion();

    QQmlEngine engine;
    engine.addImportPath(QString::fromLocal8Bit(argv[1]));
    QQmlComponent component(&engine, QUrl::fromLocalFile(QString::fromLocal8Bit(argv[2])));
    std::unique_ptr<QObject> instance(component.createWithInitialProperties(
        {{QStringLiteral("mirrorKey"), QStringLiteral("probe")}}));
    auto *window = qobject_cast<QQuickWindow *>(instance.get());
    if (!window) {
        qCritical().noquote() << component.errorString();
        return 1;
    }
    if (!roundTrip(window, QWindow::Windowed))
        return 1;
    window->showMaximized();
    if (!roundTrip(window, QWindow::Maximized))
        return 1;
    return 0;
}
