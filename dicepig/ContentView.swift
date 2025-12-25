//
//  ContentView.swift
//  dicepig
//
//  Created by 廖逸芃 on 2025/12/11.
//

import SwiftUI

extension Color {
  static let diceRed = Color(red: 199/255, green: 199/255, blue: 199/255)
}

struct ContentView: View {
  private let targetScore = 20
  @State private var playerNames = ["左邊玩家", "右邊玩家"]

  @State private var scores = [0, 0]
  @State private var wins = [0, 0]
  @State private var losses = [0, 0]

  @State private var currentPlayer = 0
  @State private var currentTurnTotal = 0
  @State private var currentDie = 1

  @State private var isGameOver = false
  @State private var winnerIndex: Int? = nil

  var body: some View {
    TabView {
      gameView
        .tabItem {
          Label("遊戲", systemImage: "dice")
        }

      settingsView
        .tabItem {
          Label("設定", systemImage: "gearshape")
        }
    }
  }

  private var gameView: some View {
    ZStack {
      // 背景
      Color.black.opacity(0.001) // 讓背景先填滿整個畫面（避免空白）
        .ignoresSafeArea()

      Image("background")
        .resizable()
        .aspectRatio(contentMode: .fit) // 完整顯示，不裁切
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
        .ignoresSafeArea()

      VStack(spacing: 24) {
        Text("小豬骰子遊戲")
          .font(.title2)
          .fontWeight(.semibold)

        HStack(spacing: 16) {
          playerView(index: 0)
          playerView(index: 1)
        }

        VStack(spacing: 12) {
          Text("現在輪到：\(playerNames[currentPlayer])")
            .font(.title3.weight(.semibold))

          Image(systemName: "die.face.\(currentDie).fill")
            .font(.system(size: 64))
            .foregroundStyle(
              Color.diceRed
            )
            .padding(8)

          Text("本回合暫存分數：\(currentTurnTotal)")
            .font(.headline)
        }

        HStack(spacing: 32) {
          Button { rollDice() } label: {
            Image("rollIcon")
              .resizable()
              .scaledToFit()
              .frame(width: 80, height: 80)
              .clipShape(Circle())
          }
          .buttonStyle(.plain)
          .disabled(isGameOver)

          Button { holdTurn() } label: {
            Text("Hold")
              .font(.title2.bold())
              .frame(maxWidth: .infinity)
              .padding()
          }
          .buttonStyle(.bordered)
          .disabled(isGameOver || currentTurnTotal == 0)
        }
        .padding(.horizontal)

        if isGameOver, let winnerIndex = winnerIndex {
          VStack(spacing: 8) {
            Text("\(playerNames[winnerIndex]) 獲勝！🎉")
              .font(.title2.bold())

            Text("最終比分：\(playerNames[0]) \(scores[0]) 分 vs \(playerNames[1]) \(scores[1]) 分")
              .font(.subheadline)

            Button { replay() } label: {
              Text("Replay 再玩一次")
                .font(.headline)
                .padding(.horizontal, 24)
                .padding(.vertical, 8)
            }
            .buttonStyle(.bordered)
            .padding(.top, 4)
          }
          .padding(.top, 8)
        }

        Spacer()
      }
      .padding()
      .foregroundStyle(Color.diceRed)
    }
  }

  private var settingsView: some View {
    VStack(spacing: 24) {
      Text("玩家名稱設定")
        .font(.title.bold())

      VStack(spacing: 16) {
        TextField("左邊玩家", text: bindingForName(0))
          .textFieldStyle(.roundedBorder)
        TextField("右邊玩家", text: bindingForName(1))
          .textFieldStyle(.roundedBorder)
      }
      .padding(.horizontal)

      Text("名稱可以隨時修改，遊戲中的顯示會立即更新")
        .font(.footnote)
        .foregroundStyle(Color.diceRed)

      Spacer()
    }
    .padding()
    .foregroundStyle(Color.diceRed)
  }

  private func bindingForName(_ index: Int) -> Binding<String> {
    Binding(
      get: { playerNames[index] },
      set: { playerNames[index] = $0 }
    )
  }

  private func playerView(index: Int) -> some View {
    let isCurrent = index == currentPlayer
    return VStack(spacing: 8) {
      Text(playerNames[index])
        .font(.headline)
      Text("總分：\(scores[index])")
        .font(.title2.bold())
      Text("戰績：\(wins[index]) 勝 \(losses[index]) 敗")
        .font(.footnote)
        .foregroundStyle(Color.diceRed)
    }
    .frame(maxWidth: .infinity)
    .padding()
    .background(
      RoundedRectangle(cornerRadius: 16)
        .strokeBorder(isCurrent ? Color.accentColor : Color.secondary, lineWidth: isCurrent ? 3 : 1)
        .background(
          RoundedRectangle(cornerRadius: 16)
            .fill(isCurrent ? Color.accentColor.opacity(0.1) : Color.clear)
        )
    )
  }

  private func rollDice () {
    guard !isGameOver else { return }
    let roll = Int.random(in: 1...6)
    currentDie = roll
    if roll == 1 {
      currentTurnTotal = 0
      switchPlayer()
    } else {
      currentTurnTotal += roll
    }
  }

  private func holdTurn() {
    guard !isGameOver else { return }
    scores[currentPlayer] += currentTurnTotal
    currentTurnTotal = 0

    if scores[currentPlayer] >= targetScore {
      isGameOver = true
      winnerIndex = currentPlayer

      wins[currentPlayer] += 1
      let loser = 1 - currentPlayer
      losses[loser] += 1
    } else {
      switchPlayer()
    }
  }

  private func switchPlayer() {
    currentPlayer = 1 - currentPlayer
  }

  private func replay() {
    scores = [0, 0]
    currentTurnTotal = 0
    currentDie = 1
    isGameOver = false
    winnerIndex = nil
    currentPlayer = 0
  }
}

#Preview {
  ContentView()
}
