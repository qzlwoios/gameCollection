//
//  HomepageController.swift
//  schulteSquare
//
//  Created by qizhangli on 2020/12/11.
//

import UIKit
import SwifterSwift
import AudioToolbox

extension Double {
    static func randomData() -> Double {
        Double(arc4random()) / Double(UInt32.max)
    }
}

//extension Color {
//    static func random() -> Color {
//        .init(red: Double.randomData(), green: Double.randomData(), blue: Double.randomData())
//    }
//}

class HomepageController: UIViewController,UICollectionViewDelegate,UICollectionViewDataSource,UICollectionViewDelegateFlowLayout {
    
    //白色蒙版
    @IBOutlet weak var maskView: UIView!
    var blurView: UIView!
    //数字视图
    @IBOutlet weak var squareCollection: UICollectionView!
    @IBOutlet weak var startBtn: UIButton!
    
    var colorlist:NSMutableArray = []//格子颜色种类
    var datalist:NSMutableArray = []//格子颜色数组
    var numberlist:NSMutableArray = []//数字数组
    var numberIndex = 1
    @IBOutlet weak var timeLabel: UILabel!//计时
    @IBOutlet weak var nextNumberTip: UILabel!
    let timer = DispatchSource.makeTimerSource()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        squareCollection.register(UINib(nibName: "HomeItemCollectionCell", bundle: Bundle.main), forCellWithReuseIdentifier: "HomeItemCollectionCell")
        
        let blurEffect = UIBlurEffect(style: .light)
        blurView = UIVisualEffectView(effect: blurEffect)
        maskView.addSubview(blurView)
        maskView.bringSubviewToFront(startBtn)
        
        //准备数据
        self.setUpData()
    }
    
    override func viewWillLayoutSubviews() {
        super.viewWillLayoutSubviews()
        squareCollection.roundCorners(UIRectCorner.allCorners, radius: 6)
        maskView.roundCorners(UIRectCorner.allCorners, radius: 6)
        startBtn.roundCorners(UIRectCorner.allCorners, radius: 6)
        blurView.frame = maskView.bounds
    }
    
    func  setUpData() {
        colorlist.addObjects(from: [
            "#7fc7fc",
            "#f56a7e",
            "#f6e07e",
            "#ffffff",
        ])
        
        for idx in 1...16 {
            numberlist.add(idx.string)
        }
        
        numberlist = self.getRandomNumber(numberlist) as! NSMutableArray
        
        var currentIndex = 0
        currentIndex = random(colorlist)
        let firstItem = colorlist[currentIndex]
        datalist.add(firstItem)
        
        for item in 0...14{
            
            let temp = colorlist.mutableCopy() as! NSMutableArray
            temp.removeObject(at: currentIndex)
            
            if(item >= 3){
                for (index,value) in temp.enumerated() {
                    if(value as! NSString == datalist[item-3] as! NSString){
                        temp.removeObject(at: index)
                    }
                }
            }
            
            let index = random(temp)
            let str = temp[index] as! NSString
            datalist.add(str)
            for (index,value) in colorlist.enumerated() {
                if(value as! NSString == str){
                    currentIndex = index
                }
            }
        }
    }
    
    func createTimer() {
        var gcdIdx = 0;
        var min = 0;
        var hour = 0;
        
        timer.schedule(deadline: DispatchTime.now(), repeating: 1, leeway: .milliseconds(10))
        timer.setEventHandler {
            gcdIdx += 1
            if(gcdIdx == 60){
                min += 1
                gcdIdx = 0;
            }
            if(min == 60){
                hour += 1
                min = 0;
            }
            
            DispatchQueue.main.sync {
                self.timeLabel.text = String(format: "%02d:%02d:%02d", hour,min,gcdIdx)
            }
        }
        timer.resume()
    }
    
    @IBAction func startPlayGame(_ sender: UIButton) {
        maskView.isHidden = true
        startBtn.isHidden = true
        //创建定时器
        self.createTimer()
    }
    
 
    func random(_ arr:NSArray) -> Int {
        let randomIndex = Int(arc4random_uniform(UInt32(arr.count)))
        return randomIndex
    }
    
    func getRandomNumber(_ temp:NSArray) -> NSArray {
        let tempArray = NSMutableArray(array: temp)
        let resultArray = NSMutableArray()
        let count = temp.count;
        for idx in 0..<count {
            let index = Int(arc4random_uniform(UInt32(count-idx)))
            resultArray.add(tempArray[index])
            tempArray.removeObject(at: index)
        }
    
        return resultArray;
    }
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return 16
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "HomeItemCollectionCell", for: indexPath) as! HomeItemCollectionCell
        cell.backView.backgroundColor = UIColor(hexString: datalist[indexPath.row] as! String)
        cell.titleLabel.text = numberlist[indexPath.row] as? String
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let width = (UIScreen.main.bounds.size.width-40)/4;
        let heigt = width
        return CGSize.init(width: width, height: heigt)
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 0
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 0
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let str = numberlist[indexPath.row] as! String
        if(str == numberIndex.string){
            numberIndex += 1
            if(numberIndex == 17){
                print("游戏结束")
                self.timer.cancel()
            }
            else{
                nextNumberTip.text = String(format: "下一个：%d", numberIndex)
            }
        }
        else{
            print("点击错误")
            AudioServicesPlaySystemSound(kSystemSoundID_Vibrate)
        }
    }
    
}
