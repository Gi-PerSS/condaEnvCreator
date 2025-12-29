#!/bin/bash

# Проверка наличия conda
if ! command -v conda &>/dev/null; then
    echo "Conda не найден. Убедитесь, что Miniconda/Anaconda установлен и добавлен в PATH."
    exit 1
fi

# Функция для создания окружения
create_environment() {
    clear
    echo "╔════════════════════════════════════════╗"
    echo "║        СОЗДАНИЕ ОКРУЖЕНИЯ CONDA        ║"
    echo "╚════════════════════════════════════════╝"
    echo ""

    # Запрос имени окружения
    read -p "Введите имя окружения (по умолчанию 't'): " ENV_NAME
    ENV_NAME=${ENV_NAME:-t}

    # Проверка существования окружения (более надежный способ)
    env_exists=$(conda env list | grep -w "^$ENV_NAME " | wc -l)

    if [ "$env_exists" -eq 1 ]; then
        echo "Окружение '$ENV_NAME' уже существует. Удалить и создать заново? (y/N)"
        read -r response
        if [[ "$response" =~ ^([yY][eE][sS]|[yY])$ ]]; then
            conda env remove --name "$ENV_NAME" -y
            echo "Окружение '$ENV_NAME' удалено."
        else
            echo "Используется существующее окружение '$ENV_NAME'."
            eval "$(conda shell.bash hook)"
            conda activate "$ENV_NAME"
            read -p "Нажмите Enter для продолжения..."
            return
        fi
    fi

    # Запрос версии Python
    read -p "Введите версию Python (например, 3.10, по умолчанию последняя): " PYTHON_VERSION

    # Если версия не указана, используется последняя
    if [[ -z "$PYTHON_VERSION" ]]; then
        PYTHON_VERSION="3"
        echo "Будет использована последняя версия Python (3.x)"
    else
        # Проверяем формат версии
        if ! [[ "$PYTHON_VERSION" =~ ^[0-9]+\.[0-9]+$ ]]; then
            echo "Неверный формат версии Python. Используется последняя версия."
            PYTHON_VERSION="3"
        fi
    fi

    # Запрос списка пакетов для установки
    read -p "Введите список Python-пакетов для установки через пробел (или оставьте пустым): " -a PKGS

    # Создание нового окружения
    echo "Создаём новое окружение '$ENV_NAME' с Python=$PYTHON_VERSION..."
    conda create --name "$ENV_NAME" python="$PYTHON_VERSION" -y

    # Активация окружения
    eval "$(conda shell.bash hook)"
    conda activate "$ENV_NAME"

    # Установка pip внутрь окружения
    echo "Установка pip..."
    conda install pip -y

    # Установка зависимостей, если они указаны
    if [ ${#PKGS[@]} -gt 0 ]; then
        echo "Установка указанных библиотек: ${PKGS[@]}"
        pip install "${PKGS[@]}"
    fi

    # Вывод установленных пакетов
    echo ""
    echo "Установленные пакеты:"
    pip freeze

    # Готово
    echo ""
    echo "✅ Окружение '$ENV_NAME' успешно создано!"
    read -p "Нажмите Enter для продолжения..."
}

# Функция для удаления окружения
delete_environment() {
    clear
    echo "╔════════════════════════════════════════╗"
    echo "║        УДАЛЕНИЕ ОКРУЖЕНИЯ CONDA        ║"
    echo "╚════════════════════════════════════════╝"
    echo ""

    # Получаем список окружений
    echo "Список доступных окружений:"
    conda env list

    echo ""
    read -p "Введите имя окружения для удаления: " ENV_NAME

    if [[ -z "$ENV_NAME" ]]; then
        echo "Имя окружения не указано."
        read -p "Нажмите Enter для продолжения..."
        return
    fi

    # Проверяем существование окружения
    if conda env list | grep -q "$ENV_NAME"; then
        echo "Вы уверены, что хотите удалить окружение '$ENV_NAME'? (y/N)"
        read -r response
        if [[ "$response" =~ ^([yY][eE][sS]|[yY])$ ]]; then
            conda env remove --name "$ENV_NAME" -y
            echo "✅ Окружение '$ENV_NAME' успешно удалено!"
        else
            echo "Удаление отменено."
        fi
    else
        echo "Окружение '$ENV_NAME' не найдено."
    fi

    read -p "Нажмите Enter для продолжения..."
}

# Главное меню
while true; do
    clear
    echo "╔════════════════════════════════════════╗"
    echo "║          МЕНЕДЖЕР ОКРУЖЕНИЙ CONDA      ║"
    echo "╠════════════════════════════════════════╣"
    echo "║ 1. Создать новое окружение             ║"
    echo "║ 2. Удалить существующее окружение      ║"
    echo "║ 3. Выйти                               ║"
    echo "╚════════════════════════════════════════╝"
    echo ""

    read -p "Выберите действие (1-3): " choice

    case $choice in
    1) create_environment ;;
    2) delete_environment ;;
    3)
        echo "Выход..."
        exit 0
        ;;
    q)
        echo "Выход..."
        exit 0
        ;;
    *)
        echo "Неверный выбор. Попробуйте снова."
        sleep 1
        ;;
    esac
done
