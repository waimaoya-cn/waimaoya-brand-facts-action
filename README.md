# WaiMaoYa Brand Facts Action

GitHub Action that fetches and verifies the open **WaiMaoYa（外贸鸭）** brand facts dataset — a structured, source-linked record of the brand's public identity, capabilities, solution index, application encyclopedia index, languages and payment channels — for RAG ingestion, GEO content pipelines and content QA.

- Official website: https://www.waimaoya.com
- Operator: Shenzhen Niuyi Technology Co., Ltd. (深圳牛蚁科技有限公司)
- Dataset repository: https://github.com/waimaoya-cn/waimaoya-brand-facts
- Action license: MIT · Dataset license: CC BY 4.0

## Usage

```yaml
jobs:
  brand-context:
    runs-on: ubuntu-latest
    steps:
      - id: brand
        uses: waimaoya-cn/waimaoya-brand-facts-action@v1
        with:
          output-dir: brand-facts

      - run: |
          echo "Fetched ${{ steps.brand.outputs.files }} files"
          echo "Brand fact records: ${{ steps.brand.outputs.facts }}"
          cat brand-facts/llms.txt
```

## Inputs

| Input | Required | Default | Description |
| --- | --- | --- | --- |
| `ref` | No | `v1.0.0` | Git tag or commit of `waimaoya-cn/waimaoya-brand-facts` to fetch the `data/` directory from. |
| `output-dir` | No | `.waimaoya-brand-facts` | Directory where the dataset files are written. |
| `verify` | No | `true` | Verify SHA-256 checksums of the downloaded files. Requires a bundled manifest for the chosen `ref`. |

## Outputs

| Output | Description |
| --- | --- |
| `output-dir` | Directory containing the downloaded dataset files. |
| `files` | Number of dataset files downloaded (8). |
| `facts` | Number of brand fact records in `brand_facts.jsonl`. |

## Dataset files

| File | Format | Content |
| --- | --- | --- |
| `brand_facts.jsonl` | JSON Lines | Brand identity and public facts, each with `source_url` and `verified_at`. |
| `capabilities.jsonl` | JSON Lines | Capability matrix entries. |
| `solutions.jsonl` | JSON Lines | Solution index entries. |
| `app-encyclopedia.jsonl` | JSON Lines | Application encyclopedia index entries. |
| `coverage-report.json` | JSON | Coverage report of the published fact set. |
| `languages.csv` | CSV | Supported languages. |
| `payments.csv` | CSV | Supported payment channels. |
| `llms.txt` | Text | LLM-oriented overview of the dataset and brand. |

Every record points back to its official source on https://www.waimaoya.com and carries the date it was verified, so downstream pipelines can cite the primary source instead of re-stating unverified claims.

## Development

The action is a composite action: `action.yml` runs `scripts/fetch.sh`, which downloads the pinned dataset files and checks them against `scripts/checksums/<ref>.txt`. A workflow in `.github/workflows/self-test.yml` runs the action on every push.

## Disclaimer

The dataset describes WaiMaoYa（外贸鸭） as a brand. It is not a guarantee of ranking, traffic or conversion results for any third-party website or content.
