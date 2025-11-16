#!/bin/bash

# --- 스크립트 설정 ---
# 커서가 설치될 디렉토리
INSTALL_DIR="$HOME/.icons"
# 커서 압축 파일 이름
ZIP_FILE="Trickcal_2ndAnniv_Mouse_Cursor.zip"
# 가상 환경 디렉토리
VENV_DIR=".venv"

# --- 함수 정의 ---
function convert_and_install_theme() {
    local source_dir="$1"
    local theme_name="$2"
    local install_path="$INSTALL_DIR/$theme_name"
    local cursor_path="$install_path/cursors"

    echo "[MONATIUM AI] '$source_dir' 변환 및 설치를 시작합니다..."

    # 설치 경로에 필요한 디렉토리 생성
    mkdir -p "$cursor_path"

    # 파일 이름 변경
    echo "[MONATIUM AI] - 한글 파일 이름을 리눅스 표준 이름으로 변경합니다..."
    local source_files=(
        "일반 선택.ani"
        "텍스트 선택.ani"
        "수직 크기 조절.ani"
        "수평 크기 조절.ani"
        "대각선 방향 크기 조절 1.ani"
        "대각선 방향 크기 조절 2.ani"
        "이동.ani"
        "도움말 선택.ani"
        "백그라운드 작업.ani"
        "사용 중.ani"
        "연결 선택.ani"
        "사용자 선택.ani"
        "대체 선택.ani"
        "위치 선택.ani"
        "정밀도 선택.ani"
        "필기.ani"
        "사용할 수 없음.ani"
    )
    local standard_names=(
        "left_ptr"
        "xterm"
        "size_ver"
        "size_hor"
        "size_fdiag"
        "size_bdiag"
        "fleur"
        "help"
        "progress"
        "wait"
        "pointer"
        "alias"
        "copy"
        "crosshair"
        "cell"
        "pencil"
        "not-allowed"
    )

    # 파일 이름 변경
    local i
    for ((i=0; i<${#source_files[@]}; i++)); do
        mv "$source_dir/${source_files[$i]}" "$source_dir/${standard_names[$i]}.ani" 2>/dev/null
    done
    
    # win2xcur를 사용하여 변환
    echo "[MONATIUM AI] 'win2xcur'를 사용하여 커서 변환을 시도합니다..."
    
    # win2xcur 실행을 위해 디렉토리 이동
    ( cd "$source_dir" && win2xcur *.ani --output "$cursor_path" )

    # index.theme 파일 생성
    echo "[MONATIUM AI] 'index.theme' 파일을 생성합니다..."
    cat <<EOF > "$install_path/index.theme"
[Icon Theme]
Name=$theme_name
Comment=$theme_name cursor theme.
Inherits=core
EOF

    # 심볼릭 링크 생성
    echo "[MONATIUM AI] 주요 커서 심볼릭 링크를 생성 중입니다..."
    cd "$cursor_path"
    ln -sf left_ptr default
    ln -sf xterm text
    ln -sf progress half-busy
    ln -sf wait watch
    ln -sf left_ptr arrow
    cd - > /dev/null

    echo "[MONATIUM AI] '$theme_name' 테마 설치가 끝났습니다."
}

# --- 스크립트 실행 ---

echo -e "
 /\\_/\\
( o.o )
 > ^ <
M A D E B Y E L E N A
"

# 1. win2xcur 설치
echo "--- 파이썬 가상 환경 설정 및 'win2xcur' 도구 설치 시작 ---"
python3 -m venv "$VENV_DIR"
source "$VENV_DIR/bin/activate"
python3 -m pip install win2xcur
if [ $? -ne 0 ]; then
    echo "오류: 'win2xcur' 설치에 실패했습니다. pip3가 설치되어 있는지 확인해 주세요."
    deactivate
    rm -rf "$VENV_DIR"
    exit 1
fi
echo "--- 'win2xcur' 설치 완료 ---"
echo ""

# 2. 압축 파일 존재 여부 확인 및 해제
if [ ! -f "$ZIP_FILE" ]; then
    echo "오류: '$ZIP_FILE' 파일을 찾을 수 없습니다. 스크립트를 파일이 있는 디렉토리에서 실행해 주세요."
    deactivate
    rm -rf "$VENV_DIR"
    exit 1
fi
echo "--- 압축 파일 해제 ---"
unzip -q "$ZIP_FILE"
echo "--- 압축 해제 완료 ---"
echo ""

# 3. _ani로 끝나는 폴더 찾기 및 변환/설치
find . -maxdepth 1 -type d -name "*_ani" | while read -r ani_folder; do
    if [[ "$ani_folder" =~ \./(.+)_ani ]]; then
        theme_name="${BASH_REMATCH[1]}"
        convert_and_install_theme "$ani_folder" "$theme_name"
        echo ""
    fi
done

# 4. 가상 환경 정리
echo "--- 파이썬 가상 환경 정리 ---"
deactivate
rm -rf "$VENV_DIR"
echo "--- 가상 환경 삭제 완료 ---"
echo ""

echo "----------------------------------------"
echo "모든 커서 테마 설치가 완료되었습니다."
echo "적용하려면 **로그아웃 후 다시 로그인**해 주세요."
echo "이후 데스크톱 설정(GNOME Tweak Tool/KDE 설정 등)에서 테마를 선택하세요."
echo "----------------------------------------"

exit 0
