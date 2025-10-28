//
//  UIView+Extension.swift
//  LightBodyTechnology
//
//  Created by Nikunj Vaghela on 01/02/24.
//

import Foundation
import UIKit

extension UIView{
    func manageVisibility(show: Bool){
        if self.isHidden != show{
            UIView.animate(withDuration: 0.1, delay: 0, options: .curveEaseOut, animations: {
                self.alpha = 0 // Changes the label's layer alpha value
            }, completion: { finished in
                self.isHidden = show // Hides the label
                self.alpha = 1 // Resets the label's alpha without un-hiding it
            })
        }
    }
    
    func fadeIn(duration: TimeInterval = 0.5, delay: TimeInterval = 0.0, completion: @escaping ((Bool) -> Void) = {(finished: Bool) -> Void in }) {
        self.alpha = 0.0

        UIView.animate(withDuration: duration, delay: delay, options: UIView.AnimationOptions.curveEaseIn, animations: {
            self.isHidden = false
            self.alpha = 1.0
        }, completion: completion)
    }

    func fadeOut(duration: TimeInterval = 0.5, delay: TimeInterval = 0.0, completion: @escaping (Bool) -> Void = {(finished: Bool) -> Void in }) {
        self.alpha = 1.0

        UIView.animate(withDuration: duration, delay: delay, options: UIView.AnimationOptions.curveEaseIn, animations: {
            self.alpha = 0.0
        }) { (completed) in
            self.isHidden = true
            completion(true)
        }
    }
    
    func roundCorners(corners: UIRectCorner, radius: CGFloat) {
          if #available(iOS 11.0, *) {
              let cornerMasks = [
                  corners.contains(.topLeft) ? CACornerMask.layerMinXMinYCorner : nil,
                  corners.contains(.topRight) ? CACornerMask.layerMaxXMinYCorner : nil,
                  corners.contains(.bottomLeft) ? CACornerMask.layerMinXMaxYCorner : nil,
                  corners.contains(.bottomRight) ? CACornerMask.layerMaxXMaxYCorner : nil,
                  corners.contains(.allCorners) ? [CACornerMask.layerMinXMinYCorner, CACornerMask.layerMaxXMinYCorner, CACornerMask.layerMinXMaxYCorner, CACornerMask.layerMaxXMaxYCorner] : nil
                  ].compactMap({ $0 })

              var maskedCorners: CACornerMask = []
              cornerMasks.forEach { (mask) in maskedCorners.insert(mask) }

              self.clipsToBounds = true
              self.layer.cornerRadius = radius
              self.layer.maskedCorners = maskedCorners
          } else {
              let path = UIBezierPath(roundedRect: self.bounds, byRoundingCorners: corners, cornerRadii: CGSize(width: radius, height: radius))
              let mask = CAShapeLayer()
              mask.path = path.cgPath
              self.layer.mask = mask
          }
      }
}

class NibView: UIView {
    override public init(frame: CGRect) {
        super.init(frame: frame)
        loadContentViewFromNib()
    }

    required public init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        loadContentViewFromNib()
    }
}

private extension NibView {
    func loadContentViewFromNib() {
        backgroundColor = UIColor.clear
        let contentView = loadNib()
        contentView.frame = bounds
        contentView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        addSubview(contentView)
    }
}

extension UIView {
    /// Loads UIView from a XIB file with the same name.
    fileprivate func loadNib() -> UIView {
        let bundle = Bundle(for: type(of: self))
        let nibName = type(of: self).description().components(separatedBy: ".").last!
        let nib = UINib(nibName: nibName, bundle: bundle)
        return nib.instantiate(withOwner: self, options: nil).first as! UIView
    }
}
extension UIImage {
    func tint(with color: UIColor) -> UIImage {
        var image = withRenderingMode(.alwaysTemplate)
        UIGraphicsBeginImageContextWithOptions(size, false, scale)
        color.set()

        image.draw(in: CGRect(origin: .zero, size: size))
        image = UIGraphicsGetImageFromCurrentImageContext()!
        UIGraphicsEndImageContext()
        return image
    }
}

extension Data {
    var hexString: String {
        let hexString = map { String(format: "%02.2hhx", $0) }.joined()
        return hexString
    }
}
