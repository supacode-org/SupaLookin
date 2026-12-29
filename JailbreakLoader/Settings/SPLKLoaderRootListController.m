//
//  SPLKLoaderRootListController.m
//  SupaLookinLoader
//
//  Created by Weirui Kong on 2026/12/29.
//
// Based on LookinLoader2 by masterKing, under the BSD 3-Clause License in ../LICENSE.

#import "SPLKLoaderRootListController.h"

@implementation SPLKLoaderRootListController

- (NSArray *)specifiers {
    if (!_specifiers) {
        _specifiers = [self loadSpecifiersFromPlistName:@"Root" target:self];
    }
    return _specifiers;
}

@end
