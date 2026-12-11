/*:
 # Задача 4. Код-ревью MR
 **Время:** ~15 мин · **Темы:** class vs struct, `final`, наследование vs композиция, общий изменяемый стейт

 ## Контекст
 Тебе прислали MR с экраном профиля и экраном итогов заказа.

 **Бизнес-правило скидки:** премиум-пользователь получает 15%, обычный — 0%.

 ## Что сделать
 1. Найди **минимум 4 проблемы** и запиши их в блок «Комментарии к MR» — так, как оставил бы в GitLab
    (что не так → чем грозит → как исправить).
 2. Отрефактори код.
 3. Добейся зелёных проверок ✅. Если меняешь API (например, инициализаторы) —
    адаптируй вызовы в проверках, но **ожидаемые значения не меняй**.
 4. Сделай так, чтобы способ расчёта скидки можно было подменить (например, в тестах)
    **без наследования**, и допиши проверку с фейковым калькулятором в конце файла.
 */
import Foundation

// MARK: - Код из MR

class User {
    var name: String
    var isPremium: Bool

    init(name: String, isPremium: Bool) {
        self.name = name
        self.isPremium = isPremium
    }
}

class DiscountCalculator {
    func discount(for user: User, amount: Decimal) -> Decimal {
        user.isPremium ? amount * 10 / 100 : 0
    }
}

class PremiumDiscountCalculator: DiscountCalculator {
    override func discount(for user: User, amount: Decimal) -> Decimal {
        amount * 15 / 100
    }
}

class ProfileScreen {
    var user: User

    init(user: User) {
        self.user = user
    }

    func previewNameChange(_ newName: String) -> String {
        let draft = user
        draft.name = newName
        return "Будет: \(draft.name)"
    }
}

class OrderSummaryScreen {
    let user: User
    let calculator = PremiumDiscountCalculator()

    init(user: User) {
        self.user = user
    }

    func totalText(amount: Decimal) -> String {
        "Итого: \(amount - calculator.discount(for: user, amount: amount))"
    }
}

// MARK: - Проверки

let user = User(name: "Андрей", isPremium: false)
let premiumUser = User(name: "Мария", isPremium: true)

let profile = ProfileScreen(user: user)
check(profile.previewNameChange("Andrew"), "Будет: Andrew", "Превью нового имени")
check(user.name, "Андрей", "Превью не меняет исходного пользователя")

check(OrderSummaryScreen(user: user).totalText(amount: 1000), "Итого: 1000", "Без премиума скидки нет")
check(OrderSummaryScreen(user: premiumUser).totalText(amount: 1000), "Итого: 850", "Премиум — скидка 15%")

// TODO: создай OrderSummaryScreen с фейковым калькулятором, который всегда даёт скидку 100,
// и проверь, что totalText(amount: 1000) == "Итого: 900".

/*:
 ## Комментарии к MR
 1.
 2.
 3.
 4.
 */

/*:
 ---
 ## Подсказка (открывай, только если застрял)
 Направления для поиска:
 - модель данных и её семантика;
 - контракт базового метода при переопределении;
 - жёсткая зависимость от конкретного подкласса;
 - классы, открытые для наследования без причины.
 */
