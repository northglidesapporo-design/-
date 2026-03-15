#!/bin/bash
# new_manuscript.sh - 新規原稿作成スクリプト
#
# 使い方: ./scripts/new_manuscript.sh <タイトル> <種別>
# 種別: article, report, manual

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

# 引数チェック
if [ $# -lt 2 ]; then
    echo "使い方: $0 <タイトル> <種別>"
    echo "種別: article（記事）, report（レポート）, manual（マニュアル）"
    exit 1
fi

TITLE="$1"
TYPE="$2"
DATE=$(date +%Y-%m-%d)

# 種別チェック
case "$TYPE" in
    article|report|manual)
        ;;
    *)
        echo "エラー: 不明な種別 '$TYPE'"
        echo "種別: article, report, manual"
        exit 1
        ;;
esac

# スラッグ生成（タイトルを小文字・ハイフン区切りに変換）
SLUG=$(echo "$TITLE" | tr '[:upper:]' '[:lower:]' | sed 's/[^a-z0-9]/-/g' | sed 's/--*/-/g' | sed 's/^-\|-$//g')
if [ -z "$SLUG" ]; then
    SLUG="manuscript"
fi

FILENAME="${DATE}_${SLUG}.md"
TEMPLATE="$PROJECT_DIR/templates/${TYPE}.md"
OUTPUT="$PROJECT_DIR/drafts/${FILENAME}"

# テンプレートが存在するか確認
if [ ! -f "$TEMPLATE" ]; then
    echo "エラー: テンプレートが見つかりません: $TEMPLATE"
    exit 1
fi

# draftsディレクトリが存在しない場合は作成
mkdir -p "$PROJECT_DIR/drafts"

# テンプレートをコピーして日付とタイトルを置換
sed \
    -e "s/YYYY-MM-DD/$DATE/g" \
    -e "s/記事タイトル/$TITLE/g" \
    -e "s/レポートタイトル/$TITLE/g" \
    -e "s/マニュアルタイトル/$TITLE/g" \
    "$TEMPLATE" > "$OUTPUT"

echo "原稿を作成しました: $OUTPUT"
echo ""
echo "タイトル : $TITLE"
echo "種別     : $TYPE"
echo "作成日   : $DATE"
echo "ファイル : drafts/$FILENAME"
