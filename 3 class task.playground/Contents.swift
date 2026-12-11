/*:
 # Задача 3. Почему не вызывается deinit
 **Время:** ~10–15 мин · **Темы:** `deinit`, жизненный цикл объекта, захват `self` в замыкании

 ## Контекст
 ViewModel бейджа корзины подписывается на шину событий и отписывается в `deinit`.
 QA говорит: «после закрытия экрана бейдж продолжает считать, а память растёт».

 ## Что сделать
 1. **Не запуская**, предскажи вывод консоли и запиши его в блок «Мой прогноз» ниже.
 2. Запусти и сверь. Объясни, кто и почему держит ViewModel после закрытия экрана.
 3. Почини `CartBadgeViewModel` так, чтобы после закрытия экрана:
    - печатался `CartBadgeViewModel deinit`;
    - второй `post` ничего не делал;
    - подписчиков в шине было `0`.
 4. Ответь: если добавить `[weak self]`, нужен ли ещё `unsubscribe` в `deinit`?
    Что будет копиться, если его убрать?

 Готово, когда все проверки внизу зелёные ✅.

 > `aliveInstances` — тот же приём, что используют для ручного поиска утечек:
 > счётчик живых экземпляров, который растёт в `init` и падает в `deinit`.
 */
import Foundation

// MARK: - Шина событий (не меняй)

final class EventBus {
    static let shared = EventBus()
    private var handlers: [UUID: (String) -> Void] = [:]

    var subscribersCount: Int { handlers.count }

    func subscribe(_ handler: @escaping (String) -> Void) -> UUID {
        let token = UUID()
        handlers[token] = handler
        return token
    }

    func unsubscribe(_ token: UUID) {
        handlers[token] = nil
    }

    func post(_ event: String) {
        handlers.values.forEach { $0(event) }
    }
}

// MARK: - Код для починки

final class CartBadgeViewModel {
    static private(set) var aliveInstances = 0

    private(set) var count = 0
    private var token: UUID?

    init() {
        Self.aliveInstances += 1
        token = EventBus.shared.subscribe { [weak self] event in
            guard let self, event == "cart_changed" else { return }
            self.count += 1
            print("badge: \(self.count)")
        }
    }

    deinit {
        Self.aliveInstances -= 1
        if let token { EventBus.shared.unsubscribe(token) }
        print("CartBadgeViewModel deinit")
    }
}

/*:
 ## Мой прогноз вывода
 ```
 ...
 ```
 */

// MARK: - Сценарий и проверки

/// Экран открылся → пришло событие → экран закрылся (локальная переменная вышла из области видимости).
func openAndCloseCartScreen() {
    let viewModel = CartBadgeViewModel()
    EventBus.shared.post("cart_changed")
    check(viewModel.count, 1, "Пока экран открыт, бейдж обновляется")
}

openAndCloseCartScreen()
print("--- экран закрыт ---")
EventBus.shared.post("cart_changed")

check(CartBadgeViewModel.aliveInstances, 0, "ViewModel освобождена после закрытия экрана")
check(EventBus.shared.subscribersCount, 0, "Подписка снята")

/*:
 ## Мои ответы
 - Кто держит ViewModel:
 - Нужен ли `unsubscribe` при `[weak self]`:
 */
