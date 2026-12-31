# RISC-Toy Processor – 5-Stage Pipeline

## 1. Project Overview

**32-bit 5-Stage Pipelined RISC Processor 설계**

RISC-Toy ISA의 23개 명령어를 처리하는 프로세서를 설계했습니다.

명령어 처리 과정을 IF, ID, EX, MEM, WB의 5단계로 나누어 여러 명령어가 겹쳐 실행되도록 구성했습니다. 데이터 해저드는 Forwarding으로, 분기·점프의 제어 해저드는 Stall과 Delay Slot 구조로 처리했습니다.

- **Development Language:** Verilog HDL
- **Architecture:** 5-Stage Pipeline
- **Course:** 경희대학교 디지털시스템설계실험 (EE361), 2024년 1학기
- **Project Type:** 학부 팀 프로젝트
- **Role:** 역할을 나누지 않고 공동 작업 (ID · EX · MEM/WB 중심으로 참여)

## 2. Design Specification

| 항목 | 내용 |
|---|---|
| Architecture | 5-Stage Pipeline (IF, ID, EX, MEM, WB) |
| Instruction / Data Width | 32-bit |
| Instructions | 23개 |
| Register File | 32-bit × 32 (제공 모델 사용) |
| Memory | 명령어·데이터 메모리 분리, 동기식 SRAM (제공 모델 사용) |
| Data Hazard | Forwarding |
| Control Hazard | 2-cycle Stall, 1 Delay Slot |

### Instruction Set

| 분류 | 명령어 |
|---|---|
| 즉시값 연산 | `ADDI` `ANDI` `ORI` `MOVI` |
| 레지스터 연산 | `ADD` `SUB` `NEG` `NOT` `AND` `OR` `XOR` |
| 시프트·회전 | `LSR` `ASR` `SHL` `ROR` |
| 분기·점프 | `BR` `BRL` `J` `JL` |
| 메모리 접근 | `LD` `LDR` `ST` `STR` |

## 3. Architecture

### 3.1 IF Stage

PC를 갱신하고 명령어 메모리에 접근합니다. 동기식 메모리에서 명령어가 도착할 때 PC는 이미 4 증가한 상태이므로, 이전 PC(`PC_prev`)를 함께 전달해 명령어와 주소를 맞췄습니다.

![IF stage](images/if_stage.png)

### 3.2 ID Stage

`control_unit`이 명령어를 디코딩해 제어 신호를 생성합니다. 제공받은 레지스터 파일(`REGFILE`)을 연결해 값을 읽고, `sign_extend`로 즉시값을 32-bit로 확장합니다.

![ID stage](images/id_stage.png)

### 3.3 EX Stage

ALU 연산, 분기 조건 판정, 분기 주소 계산을 수행합니다. Forwarding 신호에 따라 ALU 입력을 선택합니다.

![EX stage](images/ex_stage.png)

### 3.4 MEM / WB Stage

MEM 단계에서 데이터 메모리에 접근하고, WB 단계에서 ALU 결과·메모리 데이터·PC 중 레지스터에 기록할 값을 선택합니다. 메모리 읽기 데이터는 1클럭 뒤에 출력되므로 MEM/WB 레지스터를 거치지 않고 WB 단계에 직접 연결했습니다.

![MEM and WB stage](images/mem_wb_stage.png)

## 4. Hazard Handling

### 4.1 Data Hazard – Detect and Forward

`data_hazard` 모듈이 EX 단계의 소스 레지스터(`rbE`, `rcE`)를 MEM·WB 단계의 목적 레지스터(`raM`, `raW`)와 비교합니다. 앞선 명령어가 레지스터에 값을 쓰고 Load가 아닐 때 Forwarding하며, MEM 단계를 우선합니다.

| 비교 대상 | MEM 단계와 일치 (`10`) | WB 단계와 일치 (`01`) |
|---|---|---|
| `rbE` → `ForwardAE` | `ALUResultM` 전달 | `ResultW` 전달 |
| `rcE` → `ForwardBE` | `ALUResultM` 전달 | `ResultW` 전달 |

일치하지 않으면 `00`으로 레지스터 파일에서 읽은 값을 사용합니다.

### 4.2 Control Hazard – Stall

`control_hazard` 모듈이 명령어의 opcode에서 `BR`, `BRL`, `J`, `JL`을 감지하면 2사이클 동안 `STALL`을 발생시킵니다.

- PC 갱신을 중지합니다.
- `IREQ`를 0으로 만들어 명령어 메모리 접근을 멈춥니다.
- 2사이클 후 `STALL`을 해제하고 명령어 Fetch를 재개합니다.

## 5. Verification

직접 작성한 테스트 프로그램을 시뮬레이션하고 파형으로 동작을 확인했습니다.

| 테스트 파일 | 확인 항목 |
|---|---|
| `inst_ROR&hazard.hex` | 산술·논리·시프트 연산, Forwarding |
| `inst_BRBRL.hex` | 조건 분기, link 레지스터 |
| `inst_JL&J.hex` | 점프, link 레지스터 |
| `inst_allSTLD.hex` | `ST`, `STR`, `LD`, `LDR` |

### Simulation Result

**Forwarding:** 직전 결과를 사용하는 `ORI`(19), `ADD`(20)의 값 확인

![Forwarding waveform](images/wave_forwarding.png)

**Branch:** 분기 명령어 이후 명령어 메모리가 비활성화(`CSN`)되는 구간 확인

![Branch waveform](images/wave_branch.png)

**Load / Store:** 저장한 값이 다시 읽혀 레지스터에 기록되는 과정 확인

![Load store waveform](images/wave_load_store.png)

## 6. Project Contribution

팀 프로젝트로 진행했으며, 프로세서의 RTL 설계와 검증을 팀원과 협업하여 수행했습니다.

**주요 설계 및 구현 내용**

- 5단계 파이프라인 구조와 파이프라인 레지스터 설계
- 23개 명령어의 디코딩 및 ALU 연산 구현
- Forwarding을 이용한 데이터 해저드 처리
- Stall을 이용한 제어 해저드 처리
- 테스트 프로그램 작성 및 파형 분석

## 7. Project Structure

```text
prj.RISC_TOY/
├── RISC_TOY.v
├── if_stage.v
├── id_stage.v
├── ex_stage.v
├── mem_stage.v
├── wb_stage.v
├── control_unit.v
├── ALU.v
├── sign_extend.v
├── data_hazard.v
├── control_hazard.v
├── testbench.v
├── model.v
├── inst.hex
├── prj2.f
└── custom test codes/
```

| File | Description |
|---|---|
| `RISC_TOY.v` | Top 모듈 및 파이프라인 레지스터 |
| `*_stage.v` | 단계별 모듈 |
| `control_unit.v`, `ALU.v`, `sign_extend.v` | 디코딩, 연산, 즉시값 확장 |
| `data_hazard.v`, `control_hazard.v` | Forwarding, Stall 제어 |
| `testbench.v`, `model.v` | 제공받은 Testbench 및 메모리·레지스터 파일 모델 |
| `inst.hex` | 시뮬레이션용 명령어 데이터 |
| `prj2.f` | 시뮬레이션 파일 목록 |
| `custom test codes/` | 직접 작성한 테스트 프로그램 |

## 8. Notes

프로젝트를 다시 검토하며 확인한 한계와 개선 방향입니다.

- Stall 중 delay slot 명령어가 반복 실행됨 → bubble 삽입 필요
- Load한 값을 바로 사용하는 경우를 처리하지 못함 → load-use stall 필요
- Store 데이터에 Forwarding이 적용되지 않음
- `BRL`, `LDR`, `STR`의 기준 PC가 명세(PC+4)와 다름
