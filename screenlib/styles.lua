--[[
  styles.lua
  Стили для origin new и origin lib. Библиотеки скачивают этот файл при запуске
  и показывают стили в списке Style во вкладке настроек. Чтобы добавить стиль,
  допишите его в Styles и в Order. Библиотеку менять не нужно.

  Файл содержит только данные, без функций. Цвета записываются строками hex.

  Формат стиля
    Description    короткое описание
    Colors         палитра origin new, ключи Bg, Panel, Card, CardHover, Field,
                   Stroke, StrokeHi, Text, SubText, Dim, Off, Success, Warning,
                   Error. Ключ можно пропустить, тогда берётся цвет Original.
                   Все цвета в одном стиле должны отличаться друг от друга,
                   иначе при переключении два элемента могут слиться.
    Radius         скругления origin new
                     Scale  множитель радиуса
                     Add    добавка в пикселях
                     From   радиусы меньше этого не меняются (мелкие детали)
                     Max    верхний предел
                   Радиусы от 99 (полные круги) не меняются.
    Stroke         Scale  множитель толщины рамок origin new (0 убирает рамки)
    Motion         анимации origin new
                     Speed      множитель длительности (1.2 медленнее на 20%)
                     Easing     имя Enum.EasingStyle ("Quint", "Back", "Sine")
                     Direction  имя Enum.EasingDirection ("Out", "InOut")
                   Easing применяется только к анимациям, у которых библиотека
                   не задаёт свой тип.
    Lib            настройки origin lib (у него другая тема из четырёх цветов)
                     Background, TopBar, Element   цвета hex
                     CornerRadius                  радиус от 0 до 12

  Стиль Original совпадает со встроенным в библиотеки оформлением.
  Выбранный стиль хранится в конфиге OriginNewGuiSettings.cfg (ключ style).
]]

return {
    Version = "1.0",

    Order = { "Original", "M3 Expressive" },

    Styles = {
        ["Original"] = {
            Description = "Тёмный стиль origin с тонкими рамками.",
            Colors = {
                Bg = "#0B0B10", Panel = "#0F0F15", Card = "#15151D", CardHover = "#1B1B26",
                Field = "#0E0E14", Stroke = "#262634", StrokeHi = "#42425C",
                Text = "#ECECF6", SubText = "#9898B0", Dim = "#62627A", Off = "#303040",
                Success = "#58DC8A", Warning = "#FFBE50", Error = "#FF6070",
            },
            Radius = { Scale = 1, Add = 0, From = 0, Max = 28 },
            Stroke = { Scale = 1 },
            Motion = { Speed = 1, Easing = "Quint", Direction = "Out" },
            Lib = { Background = "#121218", TopBar = "#191922", Element = "#1C1C26", CornerRadius = 6 },
        },

        -- Material 3 Expressive: тональные поверхности вместо рамок, крупные
        -- скругления, пружинящая анимация.
        ["M3 Expressive"] = {
            Description = "Material 3 Expressive: тональные поверхности, крупные скругления, пружинящая анимация.",
            Colors = {
                Bg = "#141218", Panel = "#1D1B20", Card = "#211F26", CardHover = "#2B2930",
                Field = "#0F0D13", Stroke = "#36343B", StrokeHi = "#49454F",
                Text = "#E6E0E9", SubText = "#CAC4D0", Dim = "#938F99", Off = "#3B383E",
            },
            Radius = { Scale = 1.5, Add = 2, From = 4, Max = 28 },
            Stroke = { Scale = 0.5 },
            Motion = { Speed = 1.15, Easing = "Back", Direction = "Out" },
            Lib = { Background = "#141218", TopBar = "#1D1B20", Element = "#2B2930", CornerRadius = 12 },
        },
    },
}
